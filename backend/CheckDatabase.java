import java.sql.DriverManager;

// 只读取连接信息和表数量，不修改数据库。
class CheckDatabase {
    public static void main(String[] args) throws Exception {
        try (var connection = DriverManager.getConnection(
                System.getenv("SPRING_DATASOURCE_URL"),
                System.getenv("SPRING_DATASOURCE_USERNAME"),
                System.getenv("SPRING_DATASOURCE_PASSWORD"));
             var statement = connection.createStatement()) {
            String version;
            try (var result = statement.executeQuery("SELECT DATABASE(), VERSION()")) {
                result.next();
                if (!"bug".equals(result.getString(1))) {
                    throw new IllegalStateException("连接的数据库不是 bug。");
                }
                version = result.getString(2);
            }
            int tables;
            boolean managed;
            try (var result = statement.executeQuery(
                    "SELECT COUNT(*), COALESCE(SUM(table_name = 'flyway_schema_history'), 0) "
                            + "FROM information_schema.tables WHERE table_schema = DATABASE()")) {
                result.next();
                tables = result.getInt(1);
                managed = result.getInt(2) > 0;
                System.out.println("已连接 bug，MySQL " + version + "，表数量 " + tables);
            }
            if (!version.startsWith("8.0.12") && !version.startsWith("8.4.")) {
                throw new IllegalStateException("此版本尚未完成兼容性验证。");
            }
            if (tables > 0 && !managed) {
                throw new IllegalStateException("库中已有表但没有 Flyway 历史。请先检查库结构。");
            }
        }
    }
}
