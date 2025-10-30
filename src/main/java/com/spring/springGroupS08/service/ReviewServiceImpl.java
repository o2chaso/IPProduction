package com.spring.springGroupS08.service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.springGroupS08.dao.ReviewDAO;
import com.spring.springGroupS08.vo.ProductReviewVO;
import com.spring.springGroupS08.vo.UserVO;

@Service
public class ReviewServiceImpl implements ReviewService {
	@Autowired ReviewDAO reviewDAO;
	@Autowired ProductService productService;
	
	@Override
	public List<ProductReviewVO> getReviewsByProductId(long productId) {
		List<ProductReviewVO> allReviews = reviewDAO.getReviewsByProductId(productId);
		
	// 부모 리뷰만 필터링
    Map<Long, ProductReviewVO> map = new HashMap<>();
    List<ProductReviewVO> roots = new ArrayList<>();

    for(ProductReviewVO r : allReviews) {
    	map.put(r.getReviewId(), r);
    }

    // 부모-자식 연결
    for(ProductReviewVO r : allReviews) {
    	if(r.getParentId() != null) {
    		ProductReviewVO parent = map.get(r.getParentId());
        if(parent != null) {
        	if(parent.getReplies() == null) parent.setReplies(new ArrayList<>());
          parent.getReplies().add(r);
        }
      } 
    	 else {roots.add(r);}
    }
    return roots; // 부모 리뷰만 JSP로 전달 (내부에 replies 있음)
	}

	@Transactional
	@Override
	public int addReview(long userId, long productId, String content, int rating) {
    int res = reviewDAO.addReview(userId, productId, content, rating);
    if(res > 0) {
        reviewDAO.updateProductRating(productId);
    }
    return res;
	}

  @Override
  public int addReply(long productId, long userId, String content, long parentId) {
      return reviewDAO.addReply(productId, userId, content, parentId);
  }

  @Transactional
	@Override
	public int updateReview(long reviewId, long userId, String content) {
  	// 작성자 검증
  	ProductReviewVO origin = reviewDAO.getReviewById(reviewId);
  	if(origin == null) return 0;
  	if(!origin.getUserId().equals(userId)) return -1; // 본인 아님

  	int res = reviewDAO.updateReview(reviewId, content);
  	if(res > 0) {
  		// 수정 후 평균 평점 재계산 (리뷰만 수정 시)
  		reviewDAO.updateProductRating(origin.getProductId());
  	}
  	return res;
	}
  
  @Transactional
	@Override
	public int deleteReview(long reviewId, long userId, UserVO loginUser) {
  	ProductReviewVO origin = reviewDAO.getReviewById(reviewId);
  	
  	if(origin == null) return 0;
  	boolean isAdmin = false;  
  	List<String> roles = loginUser.getRoles();  
  	if(roles != null) {  
  		for(String role : roles) {  
  			if("ROLE_ADMIN".equals(role) || "ROLE_MANAGER".equals(role) || "ROLE_SUB_MANAGER".equals(role)) {  
  				isAdmin = true;  
  	      break;  
  	    }  
  	  }  
  	}  
  	// 본인 혹은 관리자만 삭제 가능
  	if (!isAdmin && !origin.getUserId().equals(userId)) return -1;  

  	int res = reviewDAO.deleteReview(reviewId);  
  	if (res > 0) reviewDAO.updateProductRating(origin.getProductId());  
  	return res;  
	}

}
