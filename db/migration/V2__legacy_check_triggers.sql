-- MySQL 8.0.12 解析但不执行 CHECK。触发器执行同等的行级校验。
-- 新版本 MySQL 也可使用这些触发器。
DELIMITER $$

CREATE TRIGGER trg_users_insert BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF (NEW.status IN ('ACTIVE', 'DISABLED')) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_users_status';
    END IF;
END$$

CREATE TRIGGER trg_users_update BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
    IF (NEW.status IN ('ACTIVE', 'DISABLED')) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_users_status';
    END IF;
END$$

CREATE TRIGGER trg_sessions_insert BEFORE INSERT ON sessions
FOR EACH ROW
BEGIN
    IF (NEW.expires_at > NEW.created_at) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_sessions_expiry';
    END IF;
END$$

CREATE TRIGGER trg_sessions_update BEFORE UPDATE ON sessions
FOR EACH ROW
BEGIN
    IF (NEW.expires_at > NEW.created_at) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_sessions_expiry';
    END IF;
END$$

CREATE TRIGGER trg_problem_versions_insert BEFORE INSERT ON problem_versions
FOR EACH ROW
BEGIN
    IF (NEW.version_no > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_number';
    END IF;
    IF (JSON_TYPE(NEW.hints_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_hints';
    END IF;
    IF (
        NEW.input_rules_json IS NULL OR JSON_TYPE(NEW.input_rules_json) = 'OBJECT'
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_rules';
    END IF;
END$$

CREATE TRIGGER trg_problem_versions_update BEFORE UPDATE ON problem_versions
FOR EACH ROW
BEGIN
    IF (NEW.version_no > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_number';
    END IF;
    IF (JSON_TYPE(NEW.hints_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_hints';
    END IF;
    IF (
        NEW.input_rules_json IS NULL OR JSON_TYPE(NEW.input_rules_json) = 'OBJECT'
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_problem_versions_rules';
    END IF;
END$$

CREATE TRIGGER trg_test_cases_insert BEFORE INSERT ON test_cases
FOR EACH ROW
BEGIN
    IF (NEW.ordinal > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_ordinal';
    END IF;
    IF (NEW.is_public IN (0, 1)) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_visibility';
    END IF;
    IF (NEW.responses_json IS NULL OR JSON_TYPE(NEW.responses_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_responses';
    END IF;
END$$

CREATE TRIGGER trg_test_cases_update BEFORE UPDATE ON test_cases
FOR EACH ROW
BEGIN
    IF (NEW.ordinal > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_ordinal';
    END IF;
    IF (NEW.is_public IN (0, 1)) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_visibility';
    END IF;
    IF (NEW.responses_json IS NULL OR JSON_TYPE(NEW.responses_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_test_cases_responses';
    END IF;
END$$

CREATE TRIGGER trg_submissions_insert BEFORE INSERT ON submissions
FOR EACH ROW
BEGIN
    IF (
        (NEW.status = 'QUEUED' AND NEW.ai_status = 'NOT_STARTED' AND NEW.finished_at IS NULL)
        OR (NEW.status = 'RUNNING' AND NEW.ai_status IN ('NOT_STARTED', 'CHECKING') AND NEW.finished_at IS NULL)
        OR (NEW.status = 'PASSED' AND NEW.ai_status IN ('CHECKED', 'INCOMPLETE') AND NEW.finished_at IS NOT NULL)
        OR (NEW.status = 'FAILED' AND NEW.ai_status IN ('NOT_STARTED', 'CHECKED') AND NEW.finished_at IS NOT NULL)
        OR (NEW.status = 'INTERRUPTED' AND NEW.ai_status IN ('NOT_STARTED', 'INCOMPLETE') AND NEW.finished_at IS NOT NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_submissions_state';
    END IF;
END$$

CREATE TRIGGER trg_submissions_update BEFORE UPDATE ON submissions
FOR EACH ROW
BEGIN
    IF (
        (NEW.status = 'QUEUED' AND NEW.ai_status = 'NOT_STARTED' AND NEW.finished_at IS NULL)
        OR (NEW.status = 'RUNNING' AND NEW.ai_status IN ('NOT_STARTED', 'CHECKING') AND NEW.finished_at IS NULL)
        OR (NEW.status = 'PASSED' AND NEW.ai_status IN ('CHECKED', 'INCOMPLETE') AND NEW.finished_at IS NOT NULL)
        OR (NEW.status = 'FAILED' AND NEW.ai_status IN ('NOT_STARTED', 'CHECKED') AND NEW.finished_at IS NOT NULL)
        OR (NEW.status = 'INTERRUPTED' AND NEW.ai_status IN ('NOT_STARTED', 'INCOMPLETE') AND NEW.finished_at IS NOT NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_submissions_state';
    END IF;
END$$

CREATE TRIGGER trg_submission_case_results_insert BEFORE INSERT ON submission_case_results
FOR EACH ROW
BEGIN
    IF (NEW.ordinal > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_ordinal';
    END IF;
    IF (
        (NEW.source = 'PRESET' AND NEW.test_case_id IS NOT NULL)
        OR (NEW.source = 'AI' AND NEW.test_case_id IS NULL AND NEW.input_json IS NOT NULL AND NEW.expected_json IS NOT NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_source';
    END IF;
    IF (
        (NEW.status IN ('PASSED', 'FAILED') AND NEW.actual_json IS NOT NULL)
        OR NEW.status IN ('CODE_ERROR', 'TIMEOUT', 'OUTPUT_LIMIT')
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_status';
    END IF;
    IF (NEW.responses_json IS NULL OR JSON_TYPE(NEW.responses_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_responses';
    END IF;
    IF (NEW.logs_json IS NULL OR JSON_TYPE(NEW.logs_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_logs';
    END IF;
    IF (NEW.logs_truncated IN (0, 1)) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_logs_truncated';
    END IF;
END$$

CREATE TRIGGER trg_submission_case_results_update BEFORE UPDATE ON submission_case_results
FOR EACH ROW
BEGIN
    IF (NEW.ordinal > 0) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_ordinal';
    END IF;
    IF (
        (NEW.source = 'PRESET' AND NEW.test_case_id IS NOT NULL)
        OR (NEW.source = 'AI' AND NEW.test_case_id IS NULL AND NEW.input_json IS NOT NULL AND NEW.expected_json IS NOT NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_source';
    END IF;
    IF (
        (NEW.status IN ('PASSED', 'FAILED') AND NEW.actual_json IS NOT NULL)
        OR NEW.status IN ('CODE_ERROR', 'TIMEOUT', 'OUTPUT_LIMIT')
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_status';
    END IF;
    IF (NEW.responses_json IS NULL OR JSON_TYPE(NEW.responses_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_responses';
    END IF;
    IF (NEW.logs_json IS NULL OR JSON_TYPE(NEW.logs_json) = 'ARRAY') IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_logs';
    END IF;
    IF (NEW.logs_truncated IN (0, 1)) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_case_results_logs_truncated';
    END IF;
END$$

CREATE TRIGGER trg_jobs_insert BEFORE INSERT ON jobs
FOR EACH ROW
BEGIN
    IF (NEW.max_attempts > 0 AND NEW.attempt_count BETWEEN 0 AND NEW.max_attempts) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_attempts';
    END IF;
    IF (
        (NEW.status = 'RUNNING' AND NEW.lease_until IS NOT NULL AND NEW.lease_token IS NOT NULL)
        OR (NEW.status IN ('QUEUED', 'SUCCEEDED', 'FAILED') AND NEW.lease_until IS NULL AND NEW.lease_token IS NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_lease';
    END IF;
    IF (
        (NEW.type = 'JUDGE' AND NEW.submission_id IS NOT NULL AND NEW.result_version_id IS NULL)
        OR (
            NEW.type = 'GENERATE' AND NEW.submission_id IS NULL
            AND ((NEW.status = 'SUCCEEDED' AND NEW.result_version_id IS NOT NULL)
                OR (NEW.status <> 'SUCCEEDED' AND NEW.result_version_id IS NULL))
        )
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_target';
    END IF;
END$$

CREATE TRIGGER trg_jobs_update BEFORE UPDATE ON jobs
FOR EACH ROW
BEGIN
    IF (NEW.max_attempts > 0 AND NEW.attempt_count BETWEEN 0 AND NEW.max_attempts) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_attempts';
    END IF;
    IF (
        (NEW.status = 'RUNNING' AND NEW.lease_until IS NOT NULL AND NEW.lease_token IS NOT NULL)
        OR (NEW.status IN ('QUEUED', 'SUCCEEDED', 'FAILED') AND NEW.lease_until IS NULL AND NEW.lease_token IS NULL)
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_lease';
    END IF;
    IF (
        (NEW.type = 'JUDGE' AND NEW.submission_id IS NOT NULL AND NEW.result_version_id IS NULL)
        OR (
            NEW.type = 'GENERATE' AND NEW.submission_id IS NULL
            AND ((NEW.status = 'SUCCEEDED' AND NEW.result_version_id IS NOT NULL)
                OR (NEW.status <> 'SUCCEEDED' AND NEW.result_version_id IS NULL))
        )
    ) IS FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ck_jobs_target';
    END IF;
END$$

DELIMITER ;

