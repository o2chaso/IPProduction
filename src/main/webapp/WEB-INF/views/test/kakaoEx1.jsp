<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<html>
<head>
<meta charset="UTF-8">
<link rel="stylesheet" href="${ctp}/resources/css/cart.css?ver=<%=System.currentTimeMillis()%>" />
<title>장바구니</title>
<script>
'use strict'

// 아직 기능 미구현이니까 로딩만 확인용
document.addEventListener("DOMContentLoaded", () => {
  console.log("🛒 cart.jsp loaded. cartList =", "${fn:length(cartList)} items");
});
</script>
</head>
<body>
  <jsp:include page="/WEB-INF/views/include/nav.jsp" />
  
  <c:set var="isCartEmpty" value="${empty cartList}" />
  <div class="cart-page-wrapper ${isCartEmpty ? 'cart-empty' : ''}">
    <h2 class="cart-title">
      장바구니 (<span id="cart-count">${fn:length(cartList)}</span>)
    </h2>

    <div class="cart-container">
      <div class="cart-list-area">

        <!-- ✅ DB에 담긴 항목 표시 -->
        <c:if test="${not isCartEmpty}">
          <div class="cart-list-header">
            <label>
              <input type="checkbox" id="checkAll">
              전체 선택 (<span id="selected-count">${fn:length(cartList)}</span> / ${fn:length(cartList)})
            </label>
          </div>

          <c:forEach var="item" items="${cartList}">
            <div class="cart-item" data-cart-id="${item.cartId}" data-price="${item.salePrice}">
              <img src="${ctp}/resources/data/product/${item.imageName}" alt="${item.productName}">
              <div class="item-details">
                <p class="item-name">${item.productName}</p>
                <p class="item-final-price">
                  <fmt:formatNumber value="${item.salePrice}" pattern="#,###"/>원
                </p>
                <p>수량: ${item.quantity}</p>
                <p>총액: <fmt:formatNumber value="${item.totalPrice}" pattern="#,###"/>원</p>
              </div>
            </div>
          </c:forEach>
        </c:if>

        <!-- ✅ 장바구니 비었을 때 -->
        <c:if test="${isCartEmpty}">
          <div class="empty-cart-message">
            장바구니가 비어있습니다.<br>
            지금 바로 상품을 담고 주문해 보세요!
          </div>
        </c:if>
      </div>

      <!-- 우측 요약 영역 그대로 유지 -->
      <div class="order-summary">
        <h3>주문 예상 금액</h3>
        <div class="summary-line">
          <p>총 상품 금액:</p>
          <p><span id="subTotal">0</span>원</p>
        </div>
        <div class="summary-line">
          <p>총 배송비:</p>
          <p>+<span id="deliveryFee">0</span>원</p>
        </div>
        <hr>
        <div class="summary-total">
          <p>총 결제 금액:</p>
          <p><span id="finalTotal">0</span>원</p>
        </div>
        <button class="btn-checkout">
          총 <span id="itemCount">${fn:length(cartList)}</span>개 상품 주문하기
        </button>
      </div>
    </div>
  </div>
</body>
</html>