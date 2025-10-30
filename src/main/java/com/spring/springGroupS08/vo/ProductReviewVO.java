package com.spring.springGroupS08.vo;

import java.util.List;

import lombok.Data;

@Data
public class ProductReviewVO {
	private Long reviewId;      // DB: BIGINT
  private Long productId;     // DB: BIGINT
  private Long userId;        // DB: BIGINT (userDB.idx 참조)
  private String userName;    // ✨ 추가: 리뷰 목록 조회 시 작성자 이름 (DB JOIN 결과)
  private String content;
  private Integer rating;     // DB: TINYINT UNSIGNED (Integer로 NULL 처리 가능)
  private Long parentId;      // DB: BIGINT (대댓글 구조, Long으로 NULL 처리 및 일관성 유지)
  
  private String createdAt;
  
  // 확장팩
  private List<ProductReviewVO> replies;
}
