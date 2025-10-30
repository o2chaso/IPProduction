CREATE TABLE video_cache (
  id INT AUTO_INCREMENT PRIMARY KEY,
  channel_id VARCHAR(50) NOT NULL,
  video_id   VARCHAR(20),
  video_type VARCHAR(10), -- LIVE / UPCOMING / LATEST
  group_type VARCHAR(20),					
  title 		 VARCHAR(255),
  channel_title 			VARCHAR(100),
  add_channel_title		VARCHAR(100),
  start_time 	 DATETIME,
  published_at DATETIME,
  updated_at 	 DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
ALTER TABLE video_cache ADD UNIQUE(video_id);

CREATE TABLE api_key (
  id INT AUTO_INCREMENT PRIMARY KEY,
  key_value VARCHAR(255) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);




SELECT * FROM video_cache;

SELECT id, channel_id, video_id, start_time, published_at
FROM video_cache
ORDER BY updated_at DESC
LIMIT 5;

DROP TABLE video_cache;

