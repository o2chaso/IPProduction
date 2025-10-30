
CREATE TABLE product (
	product_id  BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '상품 고유 아이디',
	category		VARCHAR(50)   NOT NULL COMMENT '카테고리(예: 의류, 전자기기 등)',
	name				VARCHAR(100)  NOT NULL COMMENT '상품명',
	price				DECIMAL(10,2) NOT NULL COMMENT '가격(DECIMAL: 고정 소수점 숫자(10자리 중 소수점 2자리까지 저장))',
	stock			  INT DEFAULT 0 				 COMMENT '재고 수량',
	description TEXT 									 COMMENT '상품 설명',
	views				INT DEFAULT 0 				 COMMENT '조회수',
	created_at 	TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
	updated_at 	TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
						 	ON UPDATE CURRENT_TIMESTAMP         COMMENT '수정일',
	status 			TINYINT DEFAULT 1		   COMMENT '1=판매중, 0=품절, -1=삭제(TINYINT: 1바이트 정수 타입)'
) COMMENT='상품 기본정보 테이블';
ALTER TABLE product ADD COLUMN average_rating DECIMAL(2, 1) DEFAULT 0.0 COMMENT '평균 평점 (0.0~5.0)';
ALTER TABLE product ADD COLUMN review_count INT DEFAULT 0 COMMENT '총 리뷰 개수';


CREATE TABLE product_images (
  image_id      BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '이미지 고유 ID',
  product_id    BIGINT NOT NULL COMMENT '상품 ID (product 참조)',
  original_name VARCHAR(255) 		COMMENT '원본 파일명',
  stored_name   VARCHAR(255) 		COMMENT '저장된 파일명',
  size          BIGINT 					COMMENT '파일 크기 (byte)',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '등록일',
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
                ON UPDATE CURRENT_TIMESTAMP 				COMMENT '수정일',
  FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE
) COMMENT='상품 이미지 테이블';

CREATE TABLE product_reviews (
	review_id 	BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '리뷰 고유 ID',
	product_id 	BIGINT NOT NULL COMMENT '상품 ID (product 참조)',
	user_id 		BIGINT NOT NULL COMMENT '작성자 ID (userDB 참조)',
	content 		TEXT NOT NULL COMMENT '리뷰 내용',
	rating 			TINYINT UNSIGNED CHECK(rating BETWEEN 1 AND 5) COMMENT '평점 (1~5, UNSIGNED)',
	parent_id 	BIGINT COMMENT '부모 댓글 ID (대댓글 구조)',
	created_at 	TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '작성일',
	
	FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE,
	FOREIGN KEY (user_id) REFERENCES userDB(idx) ON DELETE CASCADE,
	FOREIGN KEY (parent_id) REFERENCES product_reviews(review_id) ON DELETE CASCADE,

	INDEX idx_product_id (product_id), 
	INDEX idx_product_parent (product_id, parent_id)
) COMMENT='상품 리뷰/댓글 테이블';

SHOW CREATE TABLE product_reviews;
SELECT * FROM product;
SELECT * FROM product_images ORDER BY image_id DESC;

CONSTRAINT fk_order_product FOREIGN KEY (product_id)
REFERENCES product (product_id)
ON DELETE CASCADE

DELETE FROM product WHERE product_id = 40;

SELECT product_id, average_rating, review_count 
FROM product 
WHERE product_id = 34;

ALTER TABLE product_reviews
DROP CHECK product_reviews_chk_1;

ALTER TABLE product_reviews
MODIFY rating TINYINT NULL
CHECK (rating BETWEEN 1 AND 5 OR rating IS NULL);
