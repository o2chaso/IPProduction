<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<% pageContext.setAttribute("newLine", "\n"); %>

<%@ taglib prefix="fnc" uri="http://example.com/functions" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
 	<meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
	<link rel="stylesheet" href="${ctp}/resources/css/card.css?ver=<%=System.currentTimeMillis()%>"/>
	<link rel="stylesheet" href="${ctp}/resources/css/detail.css?ver=<%=System.currentTimeMillis()%>"/>
	<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>${product.name}</title>
	<script>
	  var loginUserId = null;
	  var loginUserRoles = [];

	  <c:if test="${not empty sLoginUser}">
	    loginUserId = '${sLoginUser.idx}';
	    loginUserRoles = [
	      <c:forEach var="role" items="${sLoginUser.roles}" varStatus="loop">
	        "${role}"<c:if test="${!loop.last}">,</c:if>
	      </c:forEach>
	    ];
	  </c:if>
	  
		'use strict'
		document.addEventListener("DOMContentLoaded", () => {
		  const cartBtn = document.querySelector(".cart-btn");
		  const productId = "${product.productId}";
		  
		  // 이미지 목록 & 확대 박스
		  const images = document.querySelectorAll(".detail-images img");
		  const zoomBox = document.getElementById("zoomBox");
		  
			// 장바구니 버튼
		  if (cartBtn) {
		    cartBtn.addEventListener("click", () => {
		      fetch("${ctp}/personal/addCart?productId=" + productId, { method: "POST" })
		        .then(res => res.text())
		        .then(msg => alert(msg))
		        .catch(error => alert("에러 발생: " + error));
		    });
		  }

			// 이미지 확대 (모든 이미지에 적용)
		  if (images.length > 0 && zoomBox) {
		    images.forEach(img => {
	      img.addEventListener("mouseenter", () => {
	        zoomBox.style.display = "block";
	        zoomBox.style.backgroundImage = "url(" + img.src + ")";
	      });

		      img.addEventListener("mouseleave", () => {
		        zoomBox.style.display = "none";
		      });
	
		      img.addEventListener("mousemove", (e) => {
		        const rect = img.getBoundingClientRect();
		        const x = ((e.clientX - rect.left) / rect.width) * 100;
		        const y = ((e.clientY - rect.top) / rect.height) * 100;
		        zoomBox.style.backgroundPosition = x + "% " + y + "%";
		      });
		    });
		  } 
		  else console.warn("이미지 또는 확대박스를 찾을 수 없습니다.");
		});
		
		// 함께 보면 좋은 상품 ---------------------------------------------------------------------------
		$(function() {
			$.ajax({
				url			 : '${ctp}/store/relatedProducts',
				type		 : 'get',
				dataType : 'json',
				data		 : {
					category  : '${product.category}',
					excludeId : '${product.productId}'
				},
				success: function(res) {
					let html = '';
					if(!res || res.length == 0) {
						html = '<p>관련 상품이 없습니다.</p>';
					}
					else {
						$.each(res, function(i, p) {
							html += "<div class='related-item' onclick=\"location.href='" + 
						          "${ctp}/store/detail?id=" + p.productId + "'\">" +
						          "<img src='" + "${ctp}/resources/data/product/" + 
						          (p.images && p.images[0] ? p.images[0].storedName : "default.jpg") + 
						          "' alt='" + p.name + "'>" +
						          "<p>" + p.name + "</p>" +
						          "<p><strong>" + p.price + "원</strong></p>" +
						          "</div>";
						});
					}
					$("#relatedProducts .related-list").html(html);
				},
				error: function(err) {
					console.log("관련상품 불러오기 실패: ", err);
				}
			});
		});
		
		// ------------------- 리뷰 관련 -------------------
		$(function() {
		  var productId = '${product.productId}';
		
		  // 리뷰 트리 렌더링 함수 (재귀)
		  function renderReplies(replies, depth) {
			  const isAdmin = loginUserRoles.includes("ROLE_ADMIN") || loginUserRoles.includes("ROLE_MANAGER") || loginUserRoles.includes("ROLE_SUB_MANAGER");
		    var html = '';
		    if (replies && replies.length > 0) {
		      $.each(replies, function(i, reply) {
		    	  html += '<div class="reply-item" style="margin-left:' + (depth * 30) + 'px;">'
		    	     +    '<div class="reply-header"><b>↳ ' + reply.userName + '</b></div>'
		    	     +    '<div class="reply-content">' + reply.content + '</div>'
		    	     +    '<div class="reply-meta">'
		    	     +      '<small>' + reply.createdAt + '</small>'
		    	     +      '<button class="btn-reply" data-parent-id="' + reply.reviewId + '">답글</button>';

			    	if(isAdmin || (loginUserId && Number(reply.userId) === Number(loginUserId))) {
			    	  html += '<button class="btn-edit" data-review-id="' + reply.reviewId + '">수정</button>'
			    	       +  '<button class="btn-delete" data-review-id="' + reply.reviewId + '">삭제</button>';
			    	}
			    	html += '</div></div>';
			    	if (reply.replies && reply.replies.length > 0) {
			    	  html += renderReplies(reply.replies, depth + 1);
			    	}
		      });
		    }
		    return html;
		  }
		
		  // 리뷰 목록 불러오기
		  function loadReviews() {
		    $.ajax({
		      url : '${ctp}/store/review',
		      type: 'get',
		      dataType: 'json',
		      data: { productId: productId },
		      success: function(res) {
		        var html = '';
		        if(!res || res.length == 0) {
		          html = '<p>아직 작성된 리뷰가 없습니다.</p>';
		        } 
		        else {
		          $.each(res, function(i, r) {
		            var stars = '';
		            for (var j = 1; j <= 5; j++) {
		              if(j <= r.rating) stars += '<i class="fa-solid fa-star"></i>';
		              else stars += '<i class="fa-regular fa-star"></i>';
		            }
		            const isAdmin = loginUserRoles.includes("ROLE_ADMIN") || loginUserRoles.includes("ROLE_MANAGER") || loginUserRoles.includes("ROLE_SUB_MANAGER");
			            html += '<div class="review-item" data-review-id="' + r.reviewId + '">'
			            +   '<div class="review-header">'
			            +     '<strong>' + r.userName + '</strong>'
			            +     '<div class="stars">' + stars + '<span>(' + r.rating + '점)</span></div>'
			            +   '</div>'
			            +   '<div class="review-content">' + r.content + '</div>'
			            +   '<div class="review-meta">'
			            +     '<small class="review-date">' + r.createdAt + '</small>'
			            +     '<button class="btn-reply" data-parent-id="' + r.reviewId + '">답글</button>';
	
						      if(isAdmin || (loginUserId && Number(r.userId) === Number(loginUserId))) {
						         html += '<button class="btn-edit" data-review-id="' + r.reviewId + '">수정</button>'
						              +  '<button class="btn-delete" data-review-id="' + r.reviewId + '">삭제</button>';
						      }
						      html += '</div>';
						      html += renderReplies(r.replies, 1);
						      html += '</div>'; // review-item 닫기
			        });
		        }
		        $('#review-list').html(html);
		      },
		      error: function(err) {
		        console.log('리뷰 목록 불러오기 실패:', err);
		      }
		    });
		  }
		  // 페이지 로드시 자동 호출
		  loadReviews();
		  
		  // 리뷰 등록
		  $('#submit-review').click(function() {
		    var content = $('#review-content').val();
		    var rating = $('#review-rating').val();
		
		    if(!content) {
		      alert('리뷰 내용을 입력해주세요.');
		      return;
		    }
		    $.ajax({
		      url: '${ctp}/store/review',
		      type: 'post',
		      data: { productId: productId, content: content, rating: rating },
		      success: function(msg) {
		        alert(msg);
		        $('#review-content').val('');
		        loadReviews();
		      },
		      error: function(err) {
		        console.log('리뷰 등록 실패:', err);
		        alert('리뷰 등록 중 오류가 발생했습니다.');
		      }
		    });
		  });
		  
		  // 답글 입력창 표시
		  $(document).on('click', '.btn-reply', function() {
		    var parentId = $(this).data('parent-id');
		    $('.reply-form').remove(); // 다른 폼 제거
		
		    var formHtml = ''
		      + '<div class="reply-form" style="margin-top:10px;">'
		      +   '<textarea class="reply-content" placeholder="답글을 입력하세요."></textarea>'
		      +   '<div>'
		      +     '<button class="btn-submit-reply" data-parent-id="' + parentId + '">등록</button>'
		      +     '<button class="btn-cancel-reply">취소</button>'
		      +   '</div>'
		      + '</div>';
		    $(this).closest('.review-item, .reply-item').append(formHtml);
		  });
		  
		  // 답글 등록
		  $(document).on('click', '.btn-submit-reply', function() {
		    var parentId = $(this).data('parent-id');
		    var content = $(this).closest('.reply-form').find('.reply-content').val();
		    if(!content) {
		      alert('답글 내용을 입력하세요.');
		      return;
		    }
		    $.ajax({
		      url : '${ctp}/store/review/reply',
		      type: 'post',
		      data: { 
		    	  productId: productId, 
		    	  parentId: parentId, 
		    	  content: content },
		      success: function(msg) {
		        alert(msg);
		        loadReviews();
		      },
		      error: function(err) {
		        console.log('답글 등록 실패:', err);
		        alert('답글 등록 중 오류 발생');
		      }
		    });
		  });
		  
		  // 답글 취소
		  $(document).on('click', '.btn-cancel-reply', function() {
		    $(this).closest('.reply-form').remove();
		  });
		  
			// 리뷰/답글 수정
		  $(document).on('click', '.btn-edit', function() {
		    var reviewId = $(this).data('review-id');
		    var $container = $(this).closest('.review-item, .reply-item');
		 		// 자식 중에서만 content를 찾기 (깊은 중첩 방지)
		    var $content = $container.children('.review-content, .reply-content');
		    if($content.length === 0) {
		      return;
		    }
		    var oldText = $content.text().trim();
		    var textarea = '<textarea class="edit-content">' + oldText + '</textarea>'
		                 + '<button class="btn-save-edit" data-id="' + reviewId + '">저장</button>'
		                 + '<button class="btn-cancel-edit">취소</button>';
		    $content.replaceWith(textarea);
		  });

			// 수정 저장
			$(document).on('click', '.btn-save-edit', function() {
			  const reviewId = $(this).data('id');
			  const newText = $(this).closest('.review-item, .reply-item').find('.edit-content').val()?.trim();
			
			  if(!newText) {
			    alert("내용을 입력하세요.");
			    return;
			  }
			
			  $.post('${ctp}/store/review/update', { reviewId, content: newText })
			    .done(function(msg) {
			      alert(msg);
			      loadReviews();
			    })
			    .fail(function(err) {
			      console.error("리뷰 수정 실패:", err);
			      alert("수정 중 오류 발생");
			    });
			 });

			// 수정 취소
		  $(document).on('click', '.btn-cancel-edit', function() {
		    loadReviews();
		  });
		  // 삭제
		  $(document).on('click', '.btn-delete', function() {
		    if(!confirm('정말 삭제하시겠습니까?')) return;
		    var reviewId = $(this).data('review-id');
		    $.post('${ctp}/store/review/delete', { reviewId: reviewId }, function(msg) {
		      alert(msg);
		      loadReviews();
		    });
		  });
		});
	</script>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	
	<div class="detail-container">
		<!-- 상품 이미지 -->
		<div class="detail-images">
			<c:if test="${not empty product.images}">
				<c:forEach var="img" items="${product.images}">
					<img src="${ctp}/resources/data/product/${img.storedName}" alt="${product.name}" />
				</c:forEach>
			</c:if>
			<c:if test="${empty product.images}">
				<img src="${ctp}/resources/data/product/default.jpg" alt="기본 이미지" />
			</c:if>
		
			<!-- 함께 보면 좋은 상품 -->
			<div id="relatedProducts" style="margin-top: 20px;">
				<h3>함께 보면 좋은 상품</h3>
				<div class="related-list"></div>
			</div>
			<!-- review-section -->
			<div id="review-section">
			  <h3>상품 리뷰</h3>
			  <div id="review-list"></div>
			  <c:if test="${not empty sLoginUser}">
			    <div id="review-form">
			      <textarea id="review-content" placeholder="리뷰를 입력하세요."></textarea>
			      <select id="review-rating">
			        <option value="5">★★★★★</option>
			        <option value="4">★★★★☆</option>
			        <option value="3">★★★☆☆</option>
			        <option value="2">★★☆☆☆</option>
			        <option value="1">★☆☆☆☆</option>
			      </select>
			      <button id="submit-review">리뷰 등록</button>
			    </div>
			  </c:if>
			  <c:if test="${empty sLoginUser}">
			    <p>리뷰를 작성하려면 <a href="${ctp}/personal/login" style="font-size: 20px; color: blue;"> 로그인 </a>이 필요합니다.</p>
			  </c:if>
			</div>
		</div>	
		
		
		<!-- 이미지 확대 -->
		<div class="zoom-preview" id="zoomBox"></div>
		
		<!-- 상품 정보 -->
		<div class="detail-info">
			<h2>${product.name}</h2>
			<!-- 평점 표시 영역 -->
			<div class="rating-area">
			  <c:choose>
			    <c:when test="${product.reviewCount > 0}">
			      <div class="stars">
			        <c:set var="rating" value="${product.averageRating}" />
			        <c:forEach begin="1" end="5" var="i">
			          <c:choose>
			            <c:when test="${i <= rating}"><i class="fa-solid fa-star"></i></c:when>
			            <c:when test="${i - rating < 1 && i - rating > 0}"><i class="fa-solid fa-star-half-stroke"></i></c:when>
			            <c:otherwise><i class="fa-regular fa-star"></i></c:otherwise>
			          </c:choose>
			        </c:forEach>
			        <span class="avg-score">
			          <fmt:formatNumber value="${product.averageRating}" pattern="0.0"/>점
			          (${product.reviewCount}개 리뷰)
			        </span>
			      </div>
			    </c:when>
			    <c:otherwise>
			      <p>아직 평점이 없습니다.</p>
			    </c:otherwise>
			  </c:choose>
			</div>
			<!-- 오른쪽: 가격 표시 -->
			<div class="price" style="margin-top: 10px;">
				<fmt:formatNumber value="${product.price}" pattern="#,###"/> 원
			</div>
			<div class="stock">
				재고: ${product.stock}개
			</div>
			<div>
				상태:
				<c:choose>
					<c:when test="${product.status == 1}">판매중</c:when>
					<c:when test="${product.status == 0}">품절</c:when>
					<c:otherwise>삭제됨</c:otherwise>
				</c:choose>
			</div>
			
			<!-- 구매 / 장바구니 버튼 -->
			<div class="btn-area">
				<c:choose>
					<c:when test="${product.status == 1}">
						<button class="buy-btn">바로 구매</button>
						<button class="cart-btn">장바구니 담기</button>
					</c:when>
					<c:otherwise>
						<button class="cart-btn" disabled style="background: #aaa;">품절된 상품입니다.</button>
					</c:otherwise>
				</c:choose>
			</div>
			
			<div class="description">
				${fn:replace(product.description, newLine, '<br>')} <!-- HTML로 저장된 경우 그대로 출력됨 -->
			</div>
		</div>
	</div>
</body>
</html>
