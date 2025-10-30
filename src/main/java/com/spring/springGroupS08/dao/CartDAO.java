package com.spring.springGroupS08.dao;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.CartVO;

@Mapper
public interface CartDAO {
	// 해당 유저의 동일 상품 장바구니 여부 확인
	CartVO getAddCart(@Param("userId") long userId, @Param("productId") long productId);
	// 기존 상품의 수량 증가(기존 + 추가 수량)
	int updateQuantity(@Param("cartId") long cartId, @Param("newQty") int newQty);
	// 새 장바구니 항목 추가
	int insertCart(@Param("vo") CartVO vo);
	// 로그인한 사용자의 장바구니 전체 목록
	List<CartVO> getCartList(@Param("userId") long userId);
	// cartId로 단일 장바구니 조회
	CartVO getCartById(@Param("cartId") long cartId);
	// 장바구니 수량 및 총합 수정
	int updateCartQty(
			@Param("cartId") long cartId, @Param("quantity") int quantity);
	
	// 장바구니 삭제 (개별, 선택, 전체) 3종 세트
	int deleteCartById(@Param("cartId") Long cartId);
	int deleteCartList(@Param("cartIds") List<Long> cartIds);
	int deleteAllCart(@Param("userId") long userId);
}
