package com.spring.springGroupS08.service;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.web.multipart.MultipartFile;

import com.spring.springGroupS08.vo.ProductVO;

public interface ProductService {

	int createProduct(ProductVO vo, List<MultipartFile> files, HttpSession session);
	List<ProductVO> getAllProduct();
	int updateStatus(long productId, int status);
	int deleteProduct(long productId, HttpSession session);
	int updateProduct(ProductVO vo);
	List<String> getAllCategories();
	List<ProductVO> getProductsByCategory(String category);
	ProductVO getProductById(long productId);
	int updateProductAll(ProductVO vo, List<MultipartFile> newFiles, List<Long> deletedIds, HttpSession session);
	List<ProductVO> getRelatedProducts(String category, long excludeId);

}
