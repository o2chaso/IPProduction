package com.spring.springGroupS08.controller;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.SessionAttribute;

import com.spring.springGroupS08.service.CartService;
import com.spring.springGroupS08.service.ProductService;
import com.spring.springGroupS08.service.ReviewService;
import com.spring.springGroupS08.vo.CartVO;
import com.spring.springGroupS08.vo.ProductReviewVO;
import com.spring.springGroupS08.vo.ProductVO;
import com.spring.springGroupS08.vo.UserVO;

@Controller
@RequestMapping({"/store", "/personal"})
public class StoreController {
	@Autowired ProductService productService;
	@Autowired CartService cartService;
	@Autowired ReviewService reviewService;
	
	@GetMapping("/store")
	public String storeGet(Model model) {
		List<ProductVO> products = productService.getAllProduct();
		model.addAttribute("products", products);
		return "store/store";
	}
	/* 상품 자세히 보기 */
	@GetMapping("/detail")
	public String detailGet(@RequestParam("id") long productId, Model model) {
		ProductVO product = productService.getProductById(productId);
		if(product == null) {
			model.addAttribute("msg", "해당 상품이 존재하지 않습니다");
			return "redirect:/store";
		}
		// 리뷰 목록 조회
		List<ProductReviewVO> reviews = reviewService.getReviewsByProductId(productId);
		model.addAttribute("reviews", reviews);
		model.addAttribute("product", product);
		return "store/detail";
	}
	
	/* 장바구니 목록 */
	@GetMapping("/cart")
	public String cartGet(HttpSession session, Model model) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if(loginUser == null) {
			model.addAttribute("msg", "로그인이 필요합니다.");
			return "/personal/login";
		}
		// DB에서 로그인한 사용자 장바구니 조회
    List<CartVO> cartList = cartService.getCartList(loginUser.getIdx());
    model.addAttribute("cartList", cartList);
    System.out.println("카트리스트" + cartList);
    // 배송비
    model.addAttribute("DELIVERY_FEE", 3000);
		return "/personal/cart";
	}
	
	/* 장바구니 추가 */
	@ResponseBody
	@PostMapping(value="/addCart", produces="text/plain; charset=UTF-8")
	public String addCartPost(@RequestParam long productId, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if(loginUser == null) return "로그인이 필요합니다.";
		int res = cartService.getAddCart(loginUser.getIdx(), productId, 1);
		return res > 0 ? "장바구니에 상품이 추가되었습니다." : "오류가 발생했습니다. 다시 시도해주세요";
	}
	
	/* 장바구니에서 수량 증가/감소 하기 */
	@ResponseBody
	@PostMapping(value="/updateCartQty", produces="text/plain; charset=UTF-8")
	public String updateCartQtyPost(@RequestParam long cartId, @RequestParam int quantity) {
		int result = cartService.updateCartQty(cartId, quantity);
		return result > 0 ? "OK" : "FAIL";
	}
	
	/* 장바구니 삭제(개별, 선택, 전체) */
	@ResponseBody
	@PostMapping("/deleteCart")
	public String deleteCartPost(@RequestParam String mode, 
															 @RequestParam(value = "cartId", required = false) List<Long> cartIds,
															 HttpSession session) {
		System.out.println("mode=" + mode + ", cartIds=" + cartIds);
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if(loginUser == null) return "로그인 후 사용해 주세요";
		
		cartService.deleteCart(mode, cartIds, loginUser.getIdx());
		return "OK";
	}
	
	/* 함께 보면 좋은 상품 */
	@ResponseBody
	@GetMapping("/relatedProducts")
	public List<ProductVO> relatedProductsGet(@RequestParam("category") String category, @RequestParam("excludeId") long excludeId) {
		return productService.getRelatedProducts(category, excludeId);
	}
	
	/* 리뷰 목록 불러오기 */
	@ResponseBody
	@GetMapping("/review")
	public List<ProductReviewVO> getReviews(@RequestParam long productId) {
		return reviewService.getReviewsByProductId(productId);
	}

	/* 리뷰 등록 */
	@ResponseBody
	@PostMapping(value="/review", produces="text/plain; charset=UTF-8")
	public String addReview(@RequestParam long productId,
	                        @RequestParam String content,
	                        @RequestParam Integer rating,
	                        HttpSession session) {
	  UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
	  if(loginUser == null) return "로그인이 필요합니다.";
	  int res = reviewService.addReview(loginUser.getIdx(), productId, content, rating);
	  return res > 0 ? "리뷰가 등록되었습니다!" : "등록 실패!";
	}
	
	/* 답글 등록 */
	@ResponseBody
	@PostMapping(value="/review/reply", produces="text/plain; charset=UTF-8")
	public String replyPost(@RequestParam long productId,
													@RequestParam long parentId,
      										@RequestParam String content,
      										@SessionAttribute(value = "sLoginUser", required = false) UserVO loginUser) {
		if(loginUser == null) return "로그인이 필요합니다.";
		
		int res = reviewService.addReply(productId, loginUser.getIdx(), content, parentId);
		return res > 0 ? "답글이 등록되었습니다!" : "등록 실패!";
	}
	
	/* 리뷰/답글 수정 */
	@ResponseBody
	@PostMapping(value="/review/update", produces="text/plain; charset=UTF-8")
	public String updateReviewPost(@RequestParam long reviewId,
																 @RequestParam String content,
																 HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if(loginUser == null) return "로그인이 필요합니다.";
	
		int res = reviewService.updateReview(reviewId, loginUser.getIdx(), content);
		if(res == -1) return "본인만 수정 가능합니다.";
		return res > 0 ? "수정 완료!" : "수정 실패!";
	}
	
	/* 리뷰/답글 삭제 */
	@ResponseBody
	@PostMapping(value="/review/delete", produces="text/plain; charset=UTF-8")
	public String deleteReviewPost(@RequestParam long reviewId, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
    if(loginUser == null) {
    	return "로그인이 필요합니다.";
    }

    long userId = loginUser.getIdx();
    int res = reviewService.deleteReview(reviewId, userId, loginUser);
    System.out.println(loginUser.getRoles());
    if (res > 0) return "리뷰가 삭제되었습니다.";
    else if (res == -1) return "본인 또는 관리자만 삭제할 수 있습니다.";
    else return "삭제 실패";
	}
}


