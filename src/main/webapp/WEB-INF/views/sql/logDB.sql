CREATE TABLE scheduler_log (
  id INT AUTO_INCREMENT PRIMARY KEY,
  job_name VARCHAR(100) NOT NULL,
  executed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  success_count INT DEFAULT 0,
  fail_count 		INT DEFAULT 0,
  message 			VARCHAR(255) DEFAULT NULL
);

INSERT INTO scheduler_log 
(job_name, executed_at, success_count, fail_count, message)
VALUES 
('dailyLogUpdate', NOW(), 23, 1, '새벽 3시 자동 갱신 완료 (테스트)');