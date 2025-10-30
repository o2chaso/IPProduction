package com.spring.springGroupS08.service;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.springGroupS08.dao.CartDAO;
import com.spring.springGroupS08.dao.ProductDAO;
import com.spring.springGroupS08.vo.CartVO;
import com.spring.springGroupS08.vo.ProductVO;

@Service
public class CartServiceImpl implements CartService {
	@Autowired CartDAO cartDAO;
	@Autowired ProductDAO productDAO;
	
	/* 장바구니 추가 */
	@Transactional
	@Override
	public int getAddCart(int userId, long productId, int quantity) {
		// 중복 상품 확인
		CartVO addCart = cartDAO.getAddCart(userId, productId);
		ProductVO product = productDAO.getProductById(productId);
		if(product == null || product.getStatus() == 0) return 0; // 품절 상품 장바구니 및 구매 방어
		
		if(addCart != null) {
			// 이미 있는 상품 -> 수량 누적
			int newQty = addCart.getQuantity() + quantity;
			return cartDAO.updateQuantity(addCart.getCartId(), newQty);
 		}
		else {
			// 장바구니에 처음 담은 상품이면 Insert
			BigDecimal total = product.getPrice().multiply(BigDecimal.valueOf(quantity));
			CartVO vo = new CartVO();
			vo.setUserId(userId);
			vo.setProductId(productId);
			vo.setQuantity(quantity);
			vo.setTotalPrice(total);
			return cartDAO.insertCart(vo);
		}
	}

	/* 로그인한 사용자의 장바구니 목록 조회 */
	@Override
	public List<CartVO> getCartList(int userId) {
		return cartDAO.getCartList(userId);
	}
	
	/* 장바구니 수량 변경 */
	@Override
	public int updateCartQty(long cartId, int quantity) {
		// 장바구니 확인
		CartVO cart = cartDAO.getCartById(cartId);
		if(cart == null) return 0;
		
		// 상품 조회(가격 계산용)
		ProductVO product = productDAO.getProductById(cart.getProductId());
		if(product == null) return 0; // 상품 없음
		
		// 총합 계산 - 결제 라인으로 뺄 예정
		// BigDecimal totalPrice = product.getPrice().multiply(BigDecimal.valueOf(quantity));
		
		// 재고 반영 - 결제 라인으로 뺄 예정
		
		return cartDAO.updateCartQty(cartId, quantity);
	}
	
	/* 장바구니 삭제(개별, 선택, 전체) */
	@Transactional
	@Override
	public void deleteCart(String mode, List<Long> cartIds, long userId) {
		if(mode == null || mode.isEmpty()) return;
		
		switch (mode) {
			case "single":
				// 단일 삭제: cartIds 안에는 1개만 들어있음
				if(cartIds != null && !cartIds.isEmpty()) cartDAO.deleteCartById(cartIds.get(0));
				break;
			
			case "selected":
				// 선택 삭제: 여러 개 선택 가능
				if(cartIds != null && !cartIds.isEmpty()) cartDAO.deleteCartList(cartIds);
				break;
				
			case "all":
				// 전체 삭제: userId로 전부 삭제(세션 or 매퍼에서 처리) 잊지말고 WHERE user_id = ? 걸어라 전체 테이블 날아간다.
				cartDAO.deleteAllCart(userId);
				break;
				
			default:
				// 방어코드: 잘못된 매개변수(mode)가 들어오면 중단
				throw new IllegalArgumentException("deleteCart switch default Error" + mode);
		}
	}
}
