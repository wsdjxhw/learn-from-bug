-- MySQL 8.4 LTS. Flyway 在已选中的空库中执行本文件。
-- Java 写入 UTC 时间。字段允许 SQL NULL 时，由 Java 区分 SQL NULL 与 JSON null。

CREATE TABLE users (
    id BIGINT NOT NULL AUTO_INCREMENT,
    username VARCHAR(64) COLLATE utf8mb4_0900_bin NOT NULL,
    password_hash VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME(3) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_users_username (username),
    CONSTRAINT ck_users_status CHECK (status IN ('ACTIVE', 'DISABLED'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE sessions (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    token_hash BINARY(32) NOT NULL,
    created_at DATETIME(3) NOT NULL,
    expires_at DATETIME(3) NOT NULL,
    revoked_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_sessions_token_hash (token_hash),
    KEY ix_sessions_user_revoked (user_id, revoked_at),
    KEY ix_sessions_expires (expires_at),
    CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users (id),
    CONSTRAINT ck_sessions_expiry CHECK (expires_at > created_at)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE problems (
    id BIGINT NOT NULL AUTO_INCREMENT,
    current_version_id BIGINT NULL,
    created_at DATETIME(3) NOT NULL,
    PRIMARY KEY (id),
    KEY ix_problems_current_version (id, current_version_id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE problem_versions (
    id BIGINT NOT NULL AUTO_INCREMENT,
    problem_id BIGINT NOT NULL,
    version_no INT NOT NULL,
    title VARCHAR(160) NOT NULL,
    statement TEXT NOT NULL,
    starter_code TEXT NOT NULL,
    reference_code TEXT NOT NULL,
    hints_json JSON NOT NULL,
    review_text TEXT NOT NULL,
    input_rules_json JSON NULL,
    runner_profile VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    published_at DATETIME(3) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_problem_versions_number (problem_id, version_no),
    UNIQUE KEY uk_problem_versions_owner (problem_id, id),
    CONSTRAINT fk_problem_versions_problem FOREIGN KEY (problem_id) REFERENCES problems (id),
    CONSTRAINT ck_problem_versions_number CHECK (version_no > 0),
    CONSTRAINT ck_problem_versions_hints CHECK (JSON_TYPE(hints_json) = 'ARRAY'),
    CONSTRAINT ck_problem_versions_rules CHECK (
        input_rules_json IS NULL OR JSON_TYPE(input_rules_json) = 'OBJECT'
    )
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

-- 两张表均已存在，此时再加当前版本外键。
ALTER TABLE problems
    ADD CONSTRAINT fk_problems_current_version
    FOREIGN KEY (id, current_version_id) REFERENCES problem_versions (problem_id, id);

CREATE TABLE test_cases (
    id BIGINT NOT NULL AUTO_INCREMENT,
    problem_version_id BIGINT NOT NULL,
    ordinal INT NOT NULL,
    is_public BOOLEAN NOT NULL,
    input_json JSON NOT NULL,
    expected_json JSON NOT NULL,
    responses_json JSON NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_test_cases_version_ordinal (problem_version_id, ordinal),
    CONSTRAINT fk_test_cases_version FOREIGN KEY (problem_version_id) REFERENCES problem_versions (id),
    CONSTRAINT ck_test_cases_ordinal CHECK (ordinal > 0),
    CONSTRAINT ck_test_cases_visibility CHECK (is_public IN (0, 1)),
    CONSTRAINT ck_test_cases_responses CHECK (responses_json IS NULL OR JSON_TYPE(responses_json) = 'ARRAY')
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE submissions (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    problem_id BIGINT NOT NULL,
    problem_version_id BIGINT NOT NULL,
    request_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    code TEXT NOT NULL,
    root_cause TEXT NULL,
    status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'QUEUED',
    ai_status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'NOT_STARTED',
    ai_feedback TEXT NULL,
    error_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL,
    submitted_at DATETIME(3) NOT NULL,
    updated_at DATETIME(3) NOT NULL,
    finished_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_submissions_user_request (user_id, request_key),
    KEY ix_submissions_user_history (user_id, problem_id, submitted_at DESC, id DESC),
    KEY ix_submissions_problem_version (problem_id, problem_version_id),
    CONSTRAINT fk_submissions_user FOREIGN KEY (user_id) REFERENCES users (id),
    CONSTRAINT fk_submissions_problem_version FOREIGN KEY (problem_id, problem_version_id)
        REFERENCES problem_versions (problem_id, id),
    CONSTRAINT ck_submissions_state CHECK (
        (status = 'QUEUED' AND ai_status = 'NOT_STARTED' AND finished_at IS NULL)
        OR (status = 'RUNNING' AND ai_status IN ('NOT_STARTED', 'CHECKING') AND finished_at IS NULL)
        OR (status = 'PASSED' AND ai_status IN ('CHECKED', 'INCOMPLETE') AND finished_at IS NOT NULL)
        OR (status = 'FAILED' AND ai_status IN ('NOT_STARTED', 'CHECKED') AND finished_at IS NOT NULL)
        OR (status = 'INTERRUPTED' AND ai_status IN ('NOT_STARTED', 'INCOMPLETE') AND finished_at IS NOT NULL)
    )
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE submission_case_results (
    id BIGINT NOT NULL AUTO_INCREMENT,
    submission_id BIGINT NOT NULL,
    source VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    ordinal INT NOT NULL,
    test_case_id BIGINT NULL,
    status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    input_json JSON NULL,
    responses_json JSON NULL,
    expected_json JSON NULL,
    actual_json JSON NULL,
    error_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL,
    error_message TEXT NULL,
    logs_json JSON NULL,
    logs_truncated BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    UNIQUE KEY uk_case_results_submission_order (submission_id, source, ordinal),
    KEY ix_case_results_test_case (test_case_id),
    CONSTRAINT fk_case_results_submission FOREIGN KEY (submission_id) REFERENCES submissions (id),
    CONSTRAINT fk_case_results_test_case FOREIGN KEY (test_case_id) REFERENCES test_cases (id),
    CONSTRAINT ck_case_results_ordinal CHECK (ordinal > 0),
    CONSTRAINT ck_case_results_source CHECK (
        (source = 'PRESET' AND test_case_id IS NOT NULL)
        OR (source = 'AI' AND test_case_id IS NULL AND input_json IS NOT NULL AND expected_json IS NOT NULL)
    ),
    CONSTRAINT ck_case_results_status CHECK (
        (status IN ('PASSED', 'FAILED') AND actual_json IS NOT NULL)
        OR status IN ('CODE_ERROR', 'TIMEOUT', 'OUTPUT_LIMIT')
    ),
    CONSTRAINT ck_case_results_responses CHECK (responses_json IS NULL OR JSON_TYPE(responses_json) = 'ARRAY'),
    CONSTRAINT ck_case_results_logs CHECK (logs_json IS NULL OR JSON_TYPE(logs_json) = 'ARRAY'),
    CONSTRAINT ck_case_results_logs_truncated CHECK (logs_truncated IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE jobs (
    id BIGINT NOT NULL AUTO_INCREMENT,
    type VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    dedupe_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    submission_id BIGINT NULL,
    result_version_id BIGINT NULL,
    status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'QUEUED',
    attempt_count INT NOT NULL DEFAULT 0,
    max_attempts INT NOT NULL,
    available_at DATETIME(3) NOT NULL,
    lease_until DATETIME(3) NULL,
    lease_token BINARY(16) NULL,
    last_error_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL,
    created_at DATETIME(3) NOT NULL,
    updated_at DATETIME(3) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_jobs_type_key (type, dedupe_key),
    UNIQUE KEY uk_jobs_submission (submission_id),
    UNIQUE KEY uk_jobs_result_version (result_version_id),
    KEY ix_jobs_available (status, available_at, id),
    KEY ix_jobs_expired (status, lease_until, id),
    CONSTRAINT fk_jobs_submission FOREIGN KEY (submission_id) REFERENCES submissions (id),
    CONSTRAINT fk_jobs_result_version FOREIGN KEY (result_version_id) REFERENCES problem_versions (id),
    CONSTRAINT ck_jobs_attempts CHECK (max_attempts > 0 AND attempt_count BETWEEN 0 AND max_attempts),
    CONSTRAINT ck_jobs_lease CHECK (
        (status = 'RUNNING' AND lease_until IS NOT NULL AND lease_token IS NOT NULL)
        OR (status IN ('QUEUED', 'SUCCEEDED', 'FAILED') AND lease_until IS NULL AND lease_token IS NULL)
    ),
    CONSTRAINT ck_jobs_target CHECK (
        (type = 'JUDGE' AND submission_id IS NOT NULL AND result_version_id IS NULL)
        OR (
            type = 'GENERATE' AND submission_id IS NULL
            AND ((status = 'SUCCEEDED' AND result_version_id IS NOT NULL)
                OR (status <> 'SUCCEEDED' AND result_version_id IS NULL))
        )
    )
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;
