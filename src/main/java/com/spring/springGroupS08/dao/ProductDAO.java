package com.spring.springGroupS08.dao;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.ProductImageVO;
import com.spring.springGroupS08.vo.ProductReviewVO;
import com.spring.springGroupS08.vo.ProductVO;

@Mapper
public interface ProductDAO {

	int insertProduct(@Param("vo") ProductVO vo);

	void insertProductImages(@Param("imageVO") ProductImageVO vo);

	List<ProductVO> getAllProduct();

	// 상품 상태변경
	int updateStatus(@Param("productId") long productId, @Param("status") int status);
	// 상품에 연결된 이미지 목록 조회 / 서버 파일 삭제 전에 DB에서 파일명 가져오기
	List<ProductImageVO> getProductImages(@Param("productId") long productId);
	// 상품 삭제(ON DELETE CASCADE로 연결된 이미지/리뷰도 같이 삭제)
	int deleteProduct(@Param("productId") long productId);
	int updateProduct(@Param("vo") ProductVO vo);
	int updateProductAll(@Param("vo") ProductVO vo);

	List<String> getAllCategories();

	List<ProductVO> getProductsByCategory(@Param("category") String category);

	ProductVO getProductById(@Param("productId") long productId);

	ProductImageVO getProductImageById(@Param("imageId") Long imageId);
	void deleteProductImage(@Param("imageId") Long imageId);

	void insertImagesUpdate(@Param("vo") ProductImageVO imageVO);

	// 함께 보면 좋은 상품
	List<ProductVO> getRelatedProducts(@Param("category") String category, @Param("excludeId") long excludeId);
	// 리뷰 조회
	List<ProductReviewVO> getReviewsByProductId(@Param("productId") long productId);

}
