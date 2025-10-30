package com.spring.springGroupS08.dao;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.ProductReviewVO;

@Mapper
public interface ReviewDAO {

	List<ProductReviewVO> getReviewsByProductId(@Param("productId") long productId);

	int addReview(@Param("userId") long userId, @Param("productId") long productId, @Param("content") String content, @Param("rating") int rating);

	void updateProductRating(@Param("productId") long productId);

	int addReply(@Param("productId") long productId, @Param("userId") long userId, @Param("content") String content, @Param("parentId") long parentId);

	
	ProductReviewVO getReviewById(@Param("reviewId") long reviewId);
	int updateReview(@Param("reviewId") long reviewId, @Param("content") String content);
	int deleteReview(@Param("reviewId") long reviewId);



}
