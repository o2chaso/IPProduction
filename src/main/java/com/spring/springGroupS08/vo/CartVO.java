package com.spring.springGroupS08.vo;

import java.math.BigDecimal;
import java.time.LocalDateTime;

import lombok.Data;

@Data
public class CartVO {
	private long cartId;
	private long userId;
	private long productId;
	private int quantity;
	private BigDecimal totalPrice;
	private LocalDateTime created_at;
	private LocalDateTime updated_at;
	
	// 확장팩: 조인용
	private ProductVO productVO;
	private String productName;
	private BigDecimal salePrice;
	private String imageName;
}
