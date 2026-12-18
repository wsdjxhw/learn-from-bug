package com.learnfrombug.backend;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Set;
import javax.sql.DataSource;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.springframework.boot.WebApplicationType;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.context.ConfigurableApplicationContext;

import static org.junit.jupiter.api.Assertions.*;

class MysqlMigrationIT {
    @Test
    void applicationMigratesEmptyDatabaseAndRestartsWithoutChanges() throws Exception {
        String url = requiredEnv("TEST_MYSQL_URL");
        String user = requiredEnv("TEST_MYSQL_USER");
        String password = requiredEnv("TEST_MYSQL_PASSWORD");
        assertTrue(TestMysqlUrl.isAllowed(url), "仅允许本机 learnfrombug_test_ 前缀的独立测试库");

        try (Connection connection = DriverManager.getConnection(url, user, password);
             Statement statement = connection.createStatement()) {
            try (ResultSet result = statement.executeQuery("SELECT VERSION(), DATABASE()")) {
                assertTrue(result.next());
                String version = result.getString(1);
                assertTrue(version.startsWith("8.0.12") || version.startsWith("8.4."),
                        "需要 MySQL 8.0.12 或 8.4");
                assertTrue(result.getString(2).startsWith("learnfrombug_test_"));
            }
            try (ResultSet result = statement.executeQuery(
                    "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE()")) {
                assertTrue(result.next());
                assertEquals(0, result.getInt(1), "请为此测试创建新的空库，测试不会清理已有数据库");
            }
        }

        int appliedCount;
        try (ConfigurableApplicationContext context = startApplication(url, user, password)) {
            assertDatabase(context, url);
            Flyway flyway = context.getBean(Flyway.class);
            assertEquals(0, flyway.info().pending().length);
            appliedCount = flyway.info().applied().length;
            assertTrue(appliedCount >= 1);
            assertTrue(flyway.validateWithResult().validationSuccessful);
            try (Connection connection = DriverManager.getConnection(url, user, password);
                 Statement statement = connection.createStatement();
                 ResultSet result = statement.executeQuery("SELECT COUNT(*) FROM information_schema.tables "
                         + "WHERE table_schema = DATABASE() AND table_name IN "
                         + "('users','sessions','problems','problem_versions','test_cases',"
                         + "'submissions','submission_case_results','jobs')")) {
                assertTrue(result.next());
                assertEquals(8, result.getInt(1));
            }
            try (Connection connection = DriverManager.getConnection(url, user, password)) {
                connection.setAutoCommit(false);
                try (Statement statement = connection.createStatement()) {
                    SQLException error = assertThrows(SQLException.class, () -> statement.executeUpdate(
                            "INSERT INTO users (username, password_hash, status, created_at) "
                                    + "VALUES ('migration_test', 'test', 'INVALID', UTC_TIMESTAMP(3))"));
                    assertEquals("45000", error.getSQLState());
                } finally {
                    connection.rollback();
                }
            }
        }
        try (ConfigurableApplicationContext context = startApplication(url, user, password)) {
            assertDatabase(context, url);
            Flyway flyway = context.getBean(Flyway.class);
            assertEquals(0, flyway.info().pending().length);
            assertEquals(appliedCount, flyway.info().applied().length);
            assertTrue(flyway.validateWithResult().validationSuccessful);
        }
    }

    private ConfigurableApplicationContext startApplication(String url, String user, String password) {
        return new SpringApplicationBuilder(BackendApplication.class)
                .web(WebApplicationType.NONE)
                .initializers(context -> {
                    // 在创建连接池和 Flyway 前检查实际生效的地址。
                    assertEquals(url, context.getEnvironment().getProperty("spring.datasource.url"));
                    assertEquals(url, context.getEnvironment().getProperty("spring.datasource.hikari.jdbc-url"));
                    assertEquals(url, context.getEnvironment().getProperty("spring.flyway.url"));
                    assertNull(context.getEnvironment().getProperty("spring.datasource.jndi-name"));
                })
                .run("--spring.profiles.active=mysql-it",
                        "--spring.datasource.url=" + url,
                        "--spring.datasource.hikari.jdbc-url=" + url,
                        "--spring.datasource.username=" + user,
                        "--spring.datasource.password=" + password,
                        "--spring.datasource.hikari.username=" + user,
                        "--spring.datasource.hikari.password=" + password,
                        "--spring.flyway.url=" + url,
                        "--spring.flyway.user=" + user,
                        "--spring.flyway.password=" + password,
                        "--spring.flyway.enabled=true");
    }

    private void assertDatabase(ConfigurableApplicationContext context, String url) throws Exception {
        try (Connection connection = context.getBean(DataSource.class).getConnection()) {
            assertTrue(connection.getMetaData().getURL().startsWith(url), "连接池必须使用测试库");
            assertEquals(url.substring(url.lastIndexOf('/') + 1), connection.getCatalog());
        }
    }

    private static String requiredEnv(String name) {
        String value = System.getenv(name);
        assertNotNull(value, "缺少环境变量 " + name);
        assertFalse(value.isBlank(), "环境变量不能为空 " + name);
        return value;
    }
}
