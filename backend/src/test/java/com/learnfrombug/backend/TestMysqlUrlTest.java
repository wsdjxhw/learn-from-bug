package com.learnfrombug.backend;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class TestMysqlUrlTest {
    @Test
    void onlyAllowsLocalDedicatedDatabases() {
        assertTrue(TestMysqlUrl.isAllowed("jdbc:mysql://127.0.0.1:3306/learnfrombug_test_migration"));
        assertTrue(TestMysqlUrl.isAllowed("jdbc:mysql://localhost:3306/learnfrombug_test_1"));
        assertFalse(TestMysqlUrl.isAllowed("jdbc:mysql://db.example:3306/learnfrombug_test_1"));
        assertFalse(TestMysqlUrl.isAllowed("jdbc:mysql://localhost:3306/production"));
        assertFalse(TestMysqlUrl.isAllowed("jdbc:mysql://localhost:3306/learnfrombug_test_1?useSSL=false"));
        assertFalse(TestMysqlUrl.isAllowed("jdbc:mysql://localhost:3306,db.example:3306/learnfrombug_test_1"));
        assertFalse(TestMysqlUrl.isAllowed(null));
    }
}
