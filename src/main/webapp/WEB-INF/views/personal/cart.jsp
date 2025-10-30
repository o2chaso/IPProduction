<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<html>
<head>
<meta charset="UTF-8">
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<link rel="stylesheet"
	href="${ctp}/resources/css/cart.css?ver=<%=System.currentTimeMillis()%>" />
<title>장바구니</title>
<style>
	/* 수량 조절 영역 */
	.item-quantity-box {
	  display: flex;
	  align-items: center;
	  gap: 6px;
	  border: 1px solid #ddd;
	  border-radius: 8px;
	  padding: 4px 8px;
	  width: fit-content;
	  background-color: #fafafa;
	}
	
	/* 버튼 공통 스타일 (+, -) */
	.item-quantity-box button {
	  width: 28px;
	  height: 28px;
	  border: none;
	  background-color: #f1f1f1;
	  border-radius: 6px;
	  font-size: 18px;
	  font-weight: 600;
	  color: #333;
	  cursor: pointer;
	  transition: all 0.2s ease;
	}
	
	/* hover 시 시각 피드백 */
	.item-quantity-box button:hover {
	  background-color: #007bff;
	  color: white;
	}
	
	/* 클릭 시 살짝 눌림 효과 */
	.item-quantity-box button:active {
	  transform: scale(0.9);
	}
	
	/* 수량 input */
	.item-quantity-box .quantity {
	  width: 36px;
	  text-align: center;
	  border: none;
	  background-color: transparent;
	  font-size: 15px;
	  font-weight: 600;
	  color: #222;
	  outline: none;
	}
</style>
<script>
	'use scrict'
	// 페이지 로드 완료 후 실행 ----------------------------------------------------------------------------------
	document.addEventListener("DOMContentLoaded", () => {
 	 console.log("🛒 cart.jsp loaded. cartList =", "${fn:length(cartList)} items");
 	 recalcTotals(); // 총합 초기 계산
	});
	
	// 전체 선택/해제 ----------------------------------------------------------------------------------
	function toggleAll(isChecked) {
	  const items = document.querySelectorAll(".item-checkbox");
	  items.forEach(function(cb) {
	    cb.checked = isChecked;
	  });
	  recalcTotals();
	}
	// 상품 계산 ----------------------------------------------------------------------------------
	function recalcTotals() {
	  let subTotal = 0;
	  const deliveryFee = parseInt("${DELIVERY_FEE}");
	  
	  const checkedItems = document.querySelectorAll(".item-checkbox:checked");
	  const totalItems = document.querySelectorAll(".item-checkbox").length;
	  
	  // 체크된 항목만 합계 계산
	  checkedItems.forEach(function(item) {
		  const cartId = item.dataset.cartId;
		  const parent = document.querySelector("[data-cart-id='"+ cartId +"']");
		  const price = parseInt(parent.dataset.price);
		  const qty = parseInt(document.getElementById("qty_" + cartId).value);
		  subTotal += price * qty;
	  });
	  
	  // 상단(선택 개수 / 전체 개수)
	  document.getElementById("selected-count").innerText = checkedItems.length;
	  document.getElementById("cart-count").innerText = totalItems;
	  
	  // 합계 계산
	  const finalTotal = subTotal > 0 ? subTotal + deliveryFee : 0;
	  document.getElementById("subTotal").innerText = subTotal.toLocaleString();
	  document.getElementById("deliveryFee").innerText = subTotal > 0 ? deliveryFee.toLocaleString() : "0";
	  document.getElementById("finalTotal").innerText = finalTotal.toLocaleString();
	  
	  const orderBtn = document.querySelector(".btn-checkout");
	  let itemCountEl = document.getElementById("itemCount");
	  
	  if(!itemCountEl) {
		  orderBtn.innerHTML = '총 <span id="itemCount">0</span>개 상품 주문하기';
		  itemCountEl = document.getElementById("itemCount");
	  }
	  
	  // 주문 버튼 상태
	  document.getElementById("itemCount").innerText = checkedItems.length;
	  if(checkedItems.length == 0) {
		  orderBtn.disabled = true;
		  orderBtn.innerText = "선택된 상품 없음"; // span이 사라지고 어쩌고 저쩌고 아 개같은..
	  }
	  else {
		  orderBtn.disabled = false;
		  orderBtn.innerHTML = '총 <span id="itemCount">' + checkedItems.length + '</span>개 상품 주문하기';
	  }
	}
	
	// 수량 변경 ----------------------------------------------------------------------------------
	function changeQty(cartId, change) {
		const qtyInput = document.getElementById("qty_" + cartId);
		let qty = parseInt(qtyInput.value) + change;
		
		// 0으로 만들 시
		if(qty < 1) {
			return;
		}
		// 화면 즉시 반영
		qtyInput.value = qty;
		
		// 개별 합계 갱신
		const selector = "[data-cart-id='" + cartId + "']";
		const item = document.querySelector(selector);
		const price = parseInt(item.dataset.price);
		let totalEl = document.getElementById("itemTotal_" + cartId);
		totalEl.innerText = (price * qty).toLocaleString() + "원";
	
		// 전체 합계 다시 계산
		recalcTotals();
		
		// Ajax 요청
		$.ajax({
			type : "post",
			url	 : "${ctp}/personal/updateCartQty",
			data : {
				cartId	 : cartId,
				quantity : qty
			},
			success: function(res) {
				if(res != "OK") {
					alert("수량 변경 실패");
				}
			},
			error: function() {
				alert("서버 오류");
			}
		});
	}
	
	// 공통 삭제 함수 ----------------------------------------------------------------------------------
	function deleteCart(mode, ids = []) {
		let msg = "";
		if(mode == "single") msg = "이 상품을 삭제하시겠습니까?";
		if(mode == "selected") msg = "선택한 상품을 삭제하시겠습니까?";
		if(mode == "all") msg = "모든 상품을 삭제하시겠습니까?";
		
		if(!confirm(msg)) return;
		
		$.ajax({
			type : "post",
			url	 : "${ctp}/personal/deleteCart",
			data : {
				mode 	 : mode,
				cartId : ids
			},
			traditional : true, // 배열 전송 시 필수(spring에서 List/배열 매핑용)
			success: function(res) {
				if(res == "OK") {
					if(mode == "single" || mode == "selected") {
						ids.forEach(function(id) {
							var el = document.querySelector("[data-cart-id='" + id + "']");
							if(el) el.remove();
						});
					}
					else if(mode == "all") {
						document.querySelectorAll(".cart-item").forEach(function(el) {
							el.remove();
						});
					}
					location.reload();
				}
			},
			error: function() {
				alert("서버 오류");
			}
		});
	}
	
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
			<!-- 왼쪽 장바구니 List -->
			<div class="cart-list-area">
			
				<c:if test="${not isCartEmpty}">
				<!-- 헤더 영역(전체 선택 / 삭제) -->
					<div class="cart-list-header">
						<label>
							<input type="checkbox" id="checkAll" onchange="toggleAll(this.checked)" checked > 전체 선택 (
							<span id="selected-count">0</span> / ${fn:length(cartList)})
						</label>
						<div class="header-actions">
							<!-- 체크된 항목들(.item-checkbox:checked)를 전부 가져와서 NodeList로 받음 -->
							<!-- NodeList를 Array로 변환(forEach/map) 사용 가능하게 -->
							<!-- 각 체크박스의 date-cart-id 값을 추출해서 cartId 배열로 만듬 -->
							<!-- deleteCart() 함수 호출, selected 모드로 cartId 배열 전달 -->
							<button class="btn-text" 
								onclick="const ids = Array.from(document.querySelectorAll('.item-checkbox:checked')).map(c => c.dataset.cartId); deleteCart('selected', ids);">
								선택 삭제</button>
							|
							<button class="btn-text" onclick="deleteCart('all')">전체 삭제</button>
						</div>
					</div>
					
					<!-- 장바구니 항목 -->
					<c:forEach var="item" items="${cartList}" varStatus="status">
						<div class="cart-item" data-cart-id="${item.cartId}"
							data-price="${item.salePrice}">
							
							<!-- 상품 선택 체크박스 -->
							<input type="checkbox" class="item-checkbox" checked
								data-cart-id="${item.cartId}" onchange="recalcTotals()">
								
							<!-- 상품 이미지 -->
							<a href="${ctp}/store/detail?id=${item.productId}" target="_blank">
								<img src="${ctp}/resources/data/product/${item.imageName}" alt="${item.productName}">
							</a>
							
							<!-- 상품 정보 -->	
							<div class="item-details">
								<p class="item-name">
									<a href="${ctp}/store/detail?id=${item.productId}" target="_blank"  
										 style="text-decoration: none !important; color: inherit;">
										${item.productName}
									</a>
								</p>
								
								<!-- 수량 조절 UI -->
								<div class="item-quantity-box">
									<button type="button" class="minus" onclick="changeQty('${item.cartId}', -1)">-</button>
									
									<input type="text" id="qty_${item.cartId}" class="quantity" value="${item.quantity}" readonly />
									
									<button type="button" class="plus" onclick="changeQty('${item.cartId}', 1)">+</button>
								</div>
								
								<!-- 가격 표시 -->
								<p class="item-price">
									<fmt:formatNumber value="${item.salePrice}" pattern="#,###" /> 원
								</p>
							</div>
							
							<!-- 개별 합계 -->
							<div class="item-total">
								<strong id="itemTotal_${item.cartId}"> <fmt:formatNumber
										value="${item.salePrice * item.quantity}" pattern="#,###" />원
								</strong>
							</div>
							
							<!-- 단일 삭제 버튼 -->
							<button class="item-delete-btn"
								onclick="deleteCart('single',[${item.cartId}])">✖</button>
						</div>
					</c:forEach>
				</c:if>
			</div>
			
			<!-- ************************************************************************************** -->
			<!-- 오른쪽 합계 -->
			<div class="order-summary">
				<h3>주문 예상 금액</h3>
				
				<div class="summary-line">
					<p>총 상품 금액:</p>
					<p><span id="subTotal">0</span>원</p>
				</div>
				
				<div class="summary-line">
					<p>총 배송비:</p>
					<p>+<span id="deliveryFee">${DELIVERY_FEE}</span>원</p>
				</div>
				
				<hr>
				<div class="summary-total">
					<p>총 결제 금액:</p>
					<p><span id="finalTotal">0</span>원</p>
				</div>
				
				<button class="btn-checkout">
					총 <span id="itemCount">0</span>개 상품 주문하기
				</button>
			</div>
		</div>
		
		<c:if test="${isCartEmpty}">
			<div class="empty-cart-message">
				장바구니가 비어있습니다.<br>지금 바로 상품을 담고 주문해 보세요!
			</div>
		</c:if>
	</div>
</body>
</html>