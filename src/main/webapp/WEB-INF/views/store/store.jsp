<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib prefix="fnc" uri="http://example.com/functions" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
 	<meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
	<link rel="stylesheet" href="${ctp}/resources/css/card.css?ver=<%=System.currentTimeMillis()%>"/>
	<link rel="stylesheet" href="${ctp}/resources/css/store.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>스토어</title>
	<style>
		/* 별점 공통 스타일 */
		.stars i {
		  color: #FFD700; /* 노란별 */
		  font-size: 14px;
		  margin-right: 2px;
		}
		.stars i.fa-regular {
		  color: #ddd;
		}
		.avg-score {
		  font-size: 13px;
		  color: #444;
		  margin-left: 4px;
		}
		.no-review {
		  font-size: 13px;
		  color: #999;
		}
	</style>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<section id="cardType" class="card__wrap nexon section">	<!-- 폰트 편하게 설정하기 위해 클래스 지정 -->
		<div class="card__inner container">
			<!-- 상품 리스트 반복 -->
			<c:forEach var="p" items="${products}" >
				<article class="card">
					<figure class="card__header">
						<!-- 첫 번째 이미지 보여주기 -->
						<c:if test="${not empty p.images}">
							<a href="${ctp}/store/detail?id=${p.productId}" target="_blank">
							<img src="${ctp}/resources/data/product/${p.images[0].storedName}"
									 alt="${p.name}" style="width: 100%; height: 200px; object-fit: cover;">
							</a>
						</c:if>
						<c:if test="${empty p.images}">
							<p>디버깅: ${ctp}/resources/data/product/default.jpg</p>
							<a href="${ctp}/store/detail?id=${p.productId}" target="_blank">
								<img src="${ctp}/resources/data/product/default.jpg"
										 alt="이미지 없음" style="width: 100%; height: 200px; object-fit: cover;">
							</a>
						</c:if>
						<!-- 품절일 경우 오버레이 표시 -->
						<c:if test="${p.status == 0}">
							<div class="soldout-overlay">품절</div>
						</c:if>
					</figure>
					
					<div class="card__body">
	          <h3 class="tit" >${p.name}</h3>
	          <!-- 평점 표시 영역 -->
						<c:choose>
						  <c:when test="${p.reviewCount > 0}">
						    <div class="stars">
						      <c:set var="rating" value="${p.averageRating}" />
						      <c:forEach begin="1" end="5" var="i">
						        <c:choose>
						          <c:when test="${i <= rating}">
						            <i class="fa-solid fa-star"></i>
						          </c:when>
						          <c:when test="${i - rating < 1 && i - rating > 0}">
						            <i class="fa-solid fa-star-half-stroke"></i>
						          </c:when>
						          <c:otherwise>
						            <i class="fa-regular fa-star"></i>
						          </c:otherwise>
						        </c:choose>
						      </c:forEach>
						      <span class="avg-score">
						        <fmt:formatNumber value="${p.averageRating}" pattern="0.0"/>점
						        (<fmt:formatNumber value="${p.reviewCount}" />)
						      </span>
						    </div>
						  </c:when>
						  <c:otherwise>
						    <div class="no-review">아직 리뷰 없음</div>
						  </c:otherwise>
						</c:choose>
	          <p class="desc">가격: <fmt:formatNumber value="${p.price}" pattern="#,###" />원</p>
	          <a class="btn" href="${ctp}/store/detail?id=${p.productId}" target="_blank">더 자세히 보기</a>
	        </div>
				</article>
			</c:forEach>
		</div>
	</section>
</body>
</html>
