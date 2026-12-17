import react from "@vitejs/plugin-react";
import { defineConfig, loadEnv } from "vite";

export default defineConfig(({ mode }) => {
  // 本地 Java 端口不同时，可以在 .env.local 里修改代理目标。
  const { API_PROXY_TARGET = "http://localhost:8080" } = loadEnv(mode, ".", "API_");

  return {
    plugins: [react()],
    server: {
      proxy: {
        // 开发时由 Vite 转发请求，浏览器统一访问同源的 /api。
        "/api": API_PROXY_TARGET,
      },
    },
  };
});
