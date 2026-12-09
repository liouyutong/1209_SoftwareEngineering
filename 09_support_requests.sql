USE white_goose_db;

CREATE TABLE IF NOT EXISTS Support_Requests (
  support_request_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  contact_name VARCHAR(100) NOT NULL,
  contact_phone VARCHAR(30) NOT NULL,
  contact_email VARCHAR(254),
  subject VARCHAR(150) NOT NULL,
  description TEXT NOT NULL,
  status ENUM('未處理','處理中','已完成') NOT NULL DEFAULT '未處理',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_support_status_created (status,created_at),
  KEY idx_support_user_created (user_id,created_at),
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
