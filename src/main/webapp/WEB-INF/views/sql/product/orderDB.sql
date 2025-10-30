CREATE TABLE orders (
  order_id     BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '주문 고유 ID',
  user_id      BIGINT NOT NULL COMMENT '유저 ID (userDB.idx 참조)',
  order_date   TIMESTAMP   DEFAULT CURRENT_TIMESTAMP COMMENT '주문일',
  status       VARCHAR(20) DEFAULT 'PENDING' COMMENT '주문 상태 (PENDING, PAID, SHIPPED, CANCELLED 등)',
  address      VARCHAR(255)  COMMENT '배송 주소',
  zipcode      VARCHAR(20)   COMMENT '우편번호',
  detail_addr  VARCHAR(255)  COMMENT '상세 주소',
  total_amount DECIMAL(10,2) COMMENT '주문 총액',
  FOREIGN KEY (user_id) REFERENCES userDB(idx) ON DELETE CASCADE
) COMMENT='주문 기본 테이블';

CREATE TABLE order_detail (
  order_detail_id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '주문 상세 고유 ID',
  order_id        BIGINT NOT NULL COMMENT '주문 ID (orders.order_id 참조)',
  product_id      BIGINT NOT NULL COMMENT '상품 ID (product.product_number 참조)',
  quantity        INT NOT NULL    COMMENT '수량',
  price           DECIMAL(10,2) NOT NULL COMMENT '상품 단가',
  subtotal        DECIMAL(10,2) NOT NULL COMMENT '총 매출 (quantity * price)',
  FOREIGN KEY (order_id)   REFERENCES orders(order_id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE
) COMMENT='주문 상세 테이블';

-- COALESCE: 왼쪽부터 차례대로 검사해서 null이 아닌 첫번째 값을 반환 / 전부 null이면 마지막 null을 반환
-- 전부 null일 경우 마지막 null 대신 0을 넣어줌
-- SUM: =SUM(A1:A10)
SELECT p.product_id, p.name, p.price,
COALESCE(SUM(od.quantity), 0) AS totalSales,
COALESCE(SUM(od.subtotal), 0) AS totalAmount
FROM product p
LEFT JOIN order_detail od ON p.product_id = od.product_id
GROUP BY p.product_id, p.name, p.price;
-- GROUP BY: 같은 상품끼리 묶어서 합계(SUM) 계산


