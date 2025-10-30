package com.spring.springGroupS08.service;

import java.util.List;

import com.spring.springGroupS08.vo.ProductReviewVO;
import com.spring.springGroupS08.vo.UserVO;

public interface ReviewService {

	// 해당 상품 리뷰 조회
	List<ProductReviewVO> getReviewsByProductId(long productId);
	// 리뷰 등록
	int addReview(long userId, long productId, String content, int rating);
	// 답글 등록
	int addReply(long productId, long userId, String content, long parentId);
	
	int updateReview(long reviewId, long userId, String content);
	int deleteReview(long reviewId, long userId, UserVO loginUser);

}
