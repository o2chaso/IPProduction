package com.spring.springGroupS08.service;

import java.util.List;

import com.spring.springGroupS08.vo.CartVO;

public interface CartService {

	int getAddCart(int userId, long productId, int quantity);

	List<CartVO> getCartList(int userId);

	int updateCartQty(long cartId, int quantity);

	void deleteCart(String mode, List<Long> cartIds, long userId);

}
