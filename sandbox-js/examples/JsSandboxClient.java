import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.FutureTask;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

public final class JsSandboxClient {
    private static final int MAX_REQUEST_BYTES = 128 * 1024;
    private static final int MAX_RESPONSE_BYTES = 64 * 1024;
    private static final long TIMEOUT_NANOS = TimeUnit.SECONDS.toNanos(4);

    private final Path node;
    private final Path runner;

    public JsSandboxClient(Path node, Path runner) {
        this.node = node.toAbsolutePath().normalize();
        this.runner = runner.toAbsolutePath().normalize();
    }

    public String execute(String requestJson) throws IOException, InterruptedException, TimeoutException {
        byte[] input = requestJson.getBytes(StandardCharsets.UTF_8);
        if (input.length > MAX_REQUEST_BYTES) {
            throw new IllegalArgumentException("沙箱请求超过 128 KiB");
        }

        var command = new ProcessBuilder(node.toString(), runner.toString());
        command.redirectError(ProcessBuilder.Redirect.DISCARD);
        command.environment().clear();
        long deadline = System.nanoTime() + TIMEOUT_NANOS;
        var process = command.start();

        var exchange = new FutureTask<>(() -> {
            // The runner reads the entire request up to EOF before writing a response.
            try (var stdin = process.getOutputStream()) {
                stdin.write(input);
            }
            try (var stdout = process.getInputStream()) {
                return stdout.readNBytes(MAX_RESPONSE_BYTES + 1);
            }
        });
        var io = new Thread(exchange, "js-sandbox-io");
        io.setDaemon(true);
        try {
            io.start();
            byte[] output;
            try {
                output = exchange.get(remaining(deadline), TimeUnit.NANOSECONDS);
            } catch (ExecutionException exception) {
                throw new IOException("沙箱进程输入输出失败", exception.getCause());
            }
            if (output.length > MAX_RESPONSE_BYTES) {
                throw new IOException("沙箱进程响应超过 64 KiB");
            }
            if (!process.waitFor(remaining(deadline), TimeUnit.NANOSECONDS)) {
                throw new TimeoutException("等待沙箱进程退出超时");
            }
            if (process.exitValue() != 0 || output.length == 0) {
                throw new IOException("沙箱进程未返回结果，退出码为 " + process.exitValue());
            }
            return new String(output, StandardCharsets.UTF_8);
        } finally {
            if (process.isAlive()) {
                process.descendants().forEach(ProcessHandle::destroyForcibly);
                process.destroyForcibly();
            }
            exchange.cancel(true);
        }
    }

    private static long remaining(long deadline) throws TimeoutException {
        long nanos = deadline - System.nanoTime();
        if (nanos <= 0) throw new TimeoutException("等待沙箱进程超时");
        return nanos;
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) throw new IllegalArgumentException("请传入 Node 和 run.mjs 的路径");
        var sandbox = new JsSandboxClient(Path.of(args[0]), Path.of(args[1]));
        System.out.println(sandbox.execute("""
                {"code":"function solve({stock}) { return stock === 0 ? '缺货' : '有货'; }","input":{"stock":0}}
                """));
        System.out.println(sandbox.execute("""
                {"code":"function solve() { while (true) {} }","input":null}
                """));
    }
}
