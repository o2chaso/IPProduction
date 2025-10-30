CREATE TABLE kakaoAddress (
	idx 			INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
	address   VARCHAR(50) NOT NULL COMMENT '지점명',
	latitude  DOUBLE NOT NULL COMMENT '위도',
	longitude DOUBLE NOT NULL COMMENT '경도'
);

DESC kakaoAddress;