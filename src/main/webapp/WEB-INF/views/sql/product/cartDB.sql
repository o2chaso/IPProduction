SHOW TABLES;
CREATE TABLE cart (
  cart_id       BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '장바구니 고유 ID',
  user_id       BIGINT NOT NULL COMMENT '유저 ID (userDB.idx 참조)',
  product_id    BIGINT NOT NULL COMMENT '상품 ID (product.product_id 참조)',
  quantity      INT DEFAULT 1 COMMENT '수량',
  total_price   DECIMAL(10,2) COMMENT '상품별 총액 (quantity * price)',
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '장바구니 담은 날짜',
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
                ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일',
  FOREIGN KEY (user_id) REFERENCES userDB(idx) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE
) COMMENT='장바구니 테이블';

SELECT * FROM cart;
DESC cart;

SELECT TABLE_NAME, CONSTRAINT_NAME, REFERENCED_TABLE_NAME, DELETE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE REFERENCED_TABLE_NAME = 'product';