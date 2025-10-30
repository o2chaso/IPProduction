package com.spring.springGroupS08.vo;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import lombok.Data;

@Data
public class ProductVO {
	private long productId;
	private String category;
	private String name;
	// 금융/결제 처럼 정확한 소수점 계산(DB DECIMAL)을 위한 필수 타입
	// Java 표준 라이브러리에서 소수점 계산이 필요할 때 사용하기 위해 제공하는 클래스
	private BigDecimal price;
	private int stock;
	private String description;
	private int views;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;
	private int status;
	
	// 확장팩
	// 리뷰 컬럼 추가
	private Double averageRating; // DB DECIMAL(2,1)에 대응 (소수점 처리)
  private Integer reviewCount;  // DB INT에 대응
  
	// 상품 이미지 관련팩
	private List<ProductImageVO> images;
	
	// 매출 관련팩(order_detail table)
	private int totalSales;					// 총 판매수량
	private BigDecimal totalAmount;	// 총 매출액
}
