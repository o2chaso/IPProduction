package com.spring.springGroupS08.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.spring.springGroupS08.service.ProductService;
import com.spring.springGroupS08.vo.ProductVO;
import com.spring.springGroupS08.vo.ProductVOList;

@Controller
@RequestMapping("/personal/admin/productService")
public class AdminProductController {
	@Autowired ProductService productService;

	@GetMapping("/productCreate")
	public String productCreateGet() { return "personal/admin/productService/productCreate"; }
	
	/* 상품등록 */
	@PostMapping("/productCreate")
	public String productCreatePost(@ModelAttribute ProductVO vo,
			@RequestParam("productImage") List<MultipartFile> files,
			HttpSession session, RedirectAttributes redirect) {
		int res = productService.createProduct(vo, files, session);
		if(res > 0) redirect.addFlashAttribute("msg", res + "개의 상품이 등록되었습니다.");
		else redirect.addFlashAttribute("msg", "상품 등록 실패");
		return "redirect:/personal/admin/productService/productCreate";
	}
	
	/* 상품 품절 및 삭제 */
	@GetMapping("/productDelete")
	public String productDeleteGet(
	    @RequestParam(value="category", required=false) String category,
	    Model model
	) {
	    List<ProductVO> products;
	    if(category != null && !category.isEmpty()) {
	        products = productService.getProductsByCategory(category); // 카테고리별 조회
	    } else {
	        products = productService.getAllProduct(); // 전체 조회
	    }

	    List<String> categories = productService.getAllCategories();

	    model.addAttribute("products", products);
	    model.addAttribute("categories", categories);
	    model.addAttribute("selectedCategory", category); // JSP에서 선택 유지
	    return "personal/admin/productService/productDelete";
	}
	
	/* 품절 처리 */
	@PostMapping("/productSoldOut") // JSP폼에서 name="productId"로 넘어온 값을 → long productId에 담아줌(바인딩)
	public String productSoldOutPost(
			@RequestParam("productId") long productId, 
			@RequestParam("status") int status,
			RedirectAttributes redirectAttributes
			) {
		// 현재 상태에 따라 반대로 바꿔줌
		int togglStatus = (status == 1) ? 0 : 1;
		
		// 1. 상품 상태값 변경 (status = 0 → 품절)
		//		구현목표 : 실제로 DB row를 삭제하지 않음 (Soft Delete 개념)
		int res = productService.updateStatus(productId, togglStatus);
		String msg = "처리 실패";
		if(res > 0) msg = (togglStatus == 1) ? "재판매 처리 완료" : "품절 처리 완료";
				
		// 2. 처리 결과를 JSP로 전달하기 위해 flash 메세지 설정
		redirectAttributes.addFlashAttribute("msg", msg);
		// 3. 작업 완료 후 다시 상품 삭제 페이지
		return "redirect:/personal/admin/productService/productDelete";
	}
	
	/* 삭제 처리 */
	@PostMapping("/productDelete")
	public String productDeletePost(
			@RequestParam("productId") long productId, HttpSession session,
			RedirectAttributes redirectAttributes
			) {
		// 1. 상품 완전 삭제 (Hard Delete)
		//		- DB product row 삭제
		//		- 외래키로 연결된 product_image, product_reviews 같이 삭제 (ON DELETE CASCADE)
		//		- 서버에 저장된 실제 이미지 파일도 삭제 (service에서 File.delete())
		int res = productService.deleteProduct(productId, session);
		redirectAttributes.addFlashAttribute("msg", res > 0 ? "삭제 완료" : "처리 실패");
		return "redirect:/personal/admin/productService/productDelete";
	}
	/* 등록된 상품 수정 */
	@PostMapping("/productUpdate")
	public String productUpdatePost(ProductVO vo, RedirectAttributes redirectAttributes) {
		int res = productService.updateProduct(vo);
		String msg = (res > 0) ? msg = "상품 수정 완료" : "수정 실패";
		redirectAttributes.addFlashAttribute("msg", msg);
		return "redirect:/personal/admin/productService/productDelete";
	}
	
	/* 선택된 상품 수정 (진짜 여기는 모르겠다. JSP부터 꼬여서 진짜 모르겠다)*/
	@PostMapping("/selectUpdate")
	public String selectUpdate(@ModelAttribute() ProductVOList products,
	                           @RequestParam(value="selectId", required=false) List<Long> selectIds,
	                           @RequestParam(required = false) String selectUpdate,
	                           @RequestParam(required = false) String selectSoldout,
	                           @RequestParam(required = false) String selectDelete,
	                           @RequestParam(value="category", required=false) String category,
	                           RedirectAttributes redirectAttributes,
	                           HttpSession session) {
	  int count = 0;
	  String msg = "처리 실패";
	  if(selectIds != null) {
	  	if(selectUpdate != null) {
		    for(ProductVO vo : products.getProducts()) {
		      if(selectIds.contains(vo.getProductId())) {
		      	count += productService.updateProduct(vo);
		      }
		    }
		    msg = (count > 0) ? count + "개 상품 수정 완료" : "수정 실패";
	  	}
	  	else if(selectSoldout != null) {
		  	for(ProductVO vo : products.getProducts()) {
		  		if(selectIds.contains(vo.getProductId())) {
		  			int toggle = (vo.getStatus() == 1) ? 0 : 1;
		  			count += productService.updateStatus(vo.getProductId(), toggle);
		  		}
		  	}
		  	msg = count + "개 상품 품절/재판매 완료";
		  }
	  	else if(selectDelete != null) {
	  		for(Long productId : selectIds) {
	  			count += productService.deleteProduct(productId, session);
	  			
	  		}
	  		msg = count + "개 상품 삭제 완료";
	  	}
	  }
	  // 카테고리 유지하도록 리다이렉트
    if(category != null && !category.isEmpty()) {
    	redirectAttributes.addAttribute("category", category);
    	redirectAttributes.addFlashAttribute("msg", msg);
      return "redirect:/personal/admin/productService/productDelete";
    }
	  redirectAttributes.addFlashAttribute("msg", msg);
	  return "redirect:/personal/admin/productService/productDelete";
	}
	
	/* 상세 정보 (JSON으로 반환)*/
	@ResponseBody
	@GetMapping(value = "/productDetail", produces = "application/json; charset=UTF-8")
	public ProductVO productDetailGet(@RequestParam("productId") long productId) {
		ProductVO product = productService.getProductById(productId);
		return product;
	}
	
	/* 모달에서 수정한 최종 정보를 받아 DB에 반영 */
	// Map<String, Object>는 AJax 요청의 결과 성공(success: boolean) 여부와 메세지(message: string) 형태로 클라이언트에게 돌려주기 휘한 JSON 응답의 표준 형식
	// Spring의 @ResponseBody가 이 Map 객체를 JSON 문자열로 자동 변환하며, Object 타입은 true, "성공" 등 다양한 데이터 타입을 담아 유연성 확보
	// 웹 페이지 리로드 없이 데이터만 주고받는(비동기 처리) Ajax / RESTful API 구현의 기본 루틴
	@ResponseBody
	@PostMapping("/productDetail")
	public Map<String, Object> productDetailPost(ProductVO vo,
			@RequestParam(value = "newProductImages", required = false) List<MultipartFile> newFiles,
			@RequestParam(value = "deletedImageIds", required = false) List<Long> deletedIds,
			HttpSession session
			){
		Map<String, Object> result = new HashMap<String, Object>();
		try {
			int res = productService.updateProductAll(vo, newFiles, deletedIds, session);
			if(res > 0) {
				result.put("success", true);
				result.put("message", "상품 정보가 성공적으로 수정되었습니다.");
			}
			else {
				result.put("success", false);
				result.put("message", "수정에 실패했습니다(DB 오류).");
			}
		} catch (Exception e) {
			// 트랜잭션, DB 오류 등 서버 오류 발생 시 처리
			result.put("success", false);
			result.put("message", "서버 처리 중 오류가 발생했습니다: " + e.getMessage());
		}
		return result;
	}
	
	
}
