DROP TABLE IF EXISTS job_queue;
DROP TABLE IF EXISTS task_audit_log;

-- 1. Main Job Queue Table
CREATE TABLE job_queue (
    job_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    task_type VARCHAR(50) NOT NULL,
    status ENUM('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED') NOT NULL DEFAULT 'PENDING',
    priority INT NOT NULL DEFAULT 5, -- 1 (Highest) to 10 (Lowest)
    payload JSON NOT NULL,
    attempts INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Composite Index for Fast Queue Polling (Status + Priority + Order)
    INDEX idx_queue_polling (status, priority ASC, job_id ASC),

    -- Multi-Valued Index on JSON Array $.tags for O(log N) array searches
    INDEX idx_json_tags ((CAST(payload->'$.tags' AS UNSIGNED ARRAY)))
) ENGINE=InnoDB;

-- 2. Audit Log Table for Task Processing Sync
CREATE TABLE task_audit_log (
    client_id INT PRIMARY KEY,
    total_jobs_processed INT NOT NULL DEFAULT 0,
    total_spend DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    last_processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Seed Data
INSERT INTO job_queue (client_id, task_type, status, priority, payload) VALUES
    (101, 'REPORT_GEN',  'PENDING', 1, '{"tier": "VIP", "price": 250.00, "tags": [10, 20]}'),
    (102, 'DATA_SYNC',   'PENDING', 2, '{"tier": "Gold", "price": 120.00, "tags": [10, 30]}'),
    (103, 'BILLING',     'PENDING', 1, '{"tier": "VIP", "price": 180.00, "tags": [20]}'),
    (104, 'EMAIL_ALERT', 'PENDING', 5, '{"tier": "Standard", "price": 50.00, "tags": [30]}'),
    (105, 'DATA_SYNC',   'PENDING', 3, '{"tier": "Gold", "price": 150.00, "tags": [10, 20, 30]}');

START TRANSACTION;

-- 1. Fetch next available high-priority PENDING job, skipping rows locked by other workers
SELECT
    job_id,
    client_id,
    task_type,
    payload->>'$.tier' AS client_tier,
    CAST(payload->>'$.price' AS DECIMAL(10,2)) AS job_price
INTO
    @selected_job_id,
    @selected_client_id,
    @selected_task_type,
    @selected_tier,
    @selected_price
FROM job_queue
WHERE status = 'PENDING'
ORDER BY priority ASC, job_id ASC
LIMIT 1
FOR UPDATE SKIP LOCKED;

-- 2. Transition job state to PROCESSING
UPDATE job_queue
SET status = 'PROCESSING',
    attempts = attempts + 1
WHERE job_id = @selected_job_id;

COMMIT;

-- Verify Extracted Variables
SELECT
    @selected_job_id AS locked_job_id,
    @selected_client_id AS client_id,
    @selected_tier AS tier,
    @selected_price AS price;

-- Safely insert or update summary statistics for a completed job without race conditions
INSERT INTO task_audit_log (client_id, total_jobs_processed, total_spend)
VALUES (@selected_client_id, 1, @selected_price) AS new_data
ON DUPLICATE KEY UPDATE
    total_jobs_processed = task_audit_log.total_jobs_processed + 1,
    total_spend = task_audit_log.total_spend + new_data.total_spend;

-- Mark job as COMPLETED
UPDATE job_queue
SET status = 'COMPLETED'
WHERE job_id = @selected_job_id;

EXPLAIN ANALYZE
SELECT
    job_id,
    client_id,
    task_type,
    payload->>'$.tier' AS tier,
    payload->'$.tags' AS tags
FROM job_queue
WHERE 20 MEMBER OF(payload->'$.tags')
  AND status = 'PENDING';
