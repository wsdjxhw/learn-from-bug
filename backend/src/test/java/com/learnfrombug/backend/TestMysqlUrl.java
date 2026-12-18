package com.learnfrombug.backend;

import java.util.regex.Pattern;

final class TestMysqlUrl {
    // 禁止远程、多主机和带参数的地址，防止测试误连其他数据库。
    private static final Pattern ALLOWED = Pattern.compile(
            "jdbc:mysql://(?:127\\.0\\.0\\.1|localhost):[0-9]{1,5}/learnfrombug_test_[a-z0-9_]+");

    private TestMysqlUrl() {}

    static boolean isAllowed(String url) {
        return url != null && ALLOWED.matcher(url).matches();
    }
}
