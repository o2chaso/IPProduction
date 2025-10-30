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
	<link rel="stylesheet" href="${ctp}/resources/css/productDelete.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>재고 관리</title>
</head>
<body class="product-manage-page">
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<jsp:include page="/WEB-INF/views/include/adminDrop.jsp" />
	<h2>재고 관리</h2>

  <!-- 알림 메시지 -->
  <c:if test="${not empty msg}">
    <script>alert("${msg}");</script>
  </c:if>

  <!-- 카테고리 선택 -->
  <div class="action-buttons">
    <select id="categorySelect" onchange="location.href='${ctp}/personal/admin/productService/productDelete?category=' + this.value">
      <option value="">--- 전체 카테고리 ---</option>
      <c:forEach var="cat" items="${categories}">
        <option value="${cat}" ${selectedCategory == cat ? 'selected' : ''}>${cat}</option>
      </c:forEach>
    </select>
  </div>

  <!-- 메인 폼 -->
  <form id="productForm" action="${ctp}/personal/admin/productService/selectUpdate" method="post">
    <input type="hidden" name="category" value="${selectedCategory}" />
    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

		<!-- 상단 액션 버튼 영역 -->
		<div class="action-bar">
		  <div class="left-btns">
		    <button type="submit" name="selectUpdate" class="update">선택 상품 수정</button>
		    <button type="submit" name="selectSoldout" class="soldout">선택 품절/재판매</button>
		    <button type="submit" name="selectDelete" class="delete">선택 상품 삭제</button>
		  </div>
		
		  <div class="right-btns">
		    <a href="${ctp}/personal/admin/productService/productCreate">상품등록</a>
		    <a href="${ctp}/personal/admin/adminMenu">돌아가기</a>
		    <a href="${ctp}/store/store">스토어 확인</a>
		  </div>
		</div>

    <!-- 상품 테이블 -->
    <table>
      <thead>
        <tr>
          <th><input type="checkbox" id="checkAll" /></th>
          <th>이미지</th>
          <th>상품명</th>
          <th>가격</th>
          <th>재고</th>
          <th>판매수</th>
          <th>매출액</th>
          <th>관리</th>
        </tr>
      </thead>

      <tbody>
        <c:forEach var="p" items="${products}" varStatus="st">
          <tr>
            <td>
              <input type="checkbox" name="selectId" value="${p.productId}" class="rowCheck" />
              <input type="hidden" name="products[${st.index}].productId" value="${p.productId}" />
              <input type="hidden" name="products[${st.index}].status" value="${p.status}" />
            </td>

            <td>
              <c:choose>
                <c:when test="${not empty p.images}">
                  <img src="${ctp}/resources/data/product/${p.images[0].storedName}" alt="상품이미지" />
                </c:when>
                <c:otherwise>
                  <img src="${ctp}/resources/data/product/default.jpg" alt="기본이미지" />
                </c:otherwise>
              </c:choose>
            </td>

            <td>
              <input type="text" value="${p.name}" 
                     class="rowName" 
                     name="products[${st.index}].name" 
                     data-id="${p.productId}" 
                     style="width:100%;height:50px;text-align:center;" />
            </td>

            <td>
              <input type="number" value="${p.price}" 
                     class="rowPrice" 
                     name="products[${st.index}].price" 
                     data-id="${p.productId}" 
                     style="width:100%;height:50px;text-align:center;" />
            </td>

            <td>
              <input type="number" value="${p.stock}" 
                     class="rowStock" 
                     name="products[${st.index}].stock" 
                     data-id="${p.productId}" 
                     style="width:100%;height:50px;text-align:center;" />
            </td>

            <td>${p.totalSales}</td>
            <td>${p.totalAmount} 원</td>

            <!-- 관리 버튼 -->
            <td>
              <div class="row-btns">
                <button type="button" class="singleUpdateBtn update" data-id="${p.productId}">수정</button>
                <button type="button" class="detailModalBtn detail" data-id="${p.productId}">상세</button>
                <button type="button"
                        class="singleSoldoutBtn ${p.status == 1 ? 'soldout' : 'resell'}"
                        data-id="${p.productId}"
                        data-status="${p.status}">
                  <c:choose>
                    <c:when test="${p.status == 1}">품절</c:when>
                    <c:otherwise>재판매</c:otherwise>
                  </c:choose>
                </button>
                <button type="button" class="deleteBtn delete" data-id="${p.productId}">삭제</button>
              </div>
            </td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </form>

  <!-- 상세 정보 모달 -->
  <div id="productDetailModal" class="modal" style="display:none;">
    <div class="modal-content">
      <span class="close-btn">&times;</span>
      <h3>[상품 ID: <span id="modalIdDisplay"></span>] 상세 정보 수정</h3>

      <form id="detailUpdateForm" action="${ctp}/personal/admin/productService/productDetail" method="post" enctype="multipart/form-data">
        <input type="hidden" name="productId" id="modalProductId" />
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

        <p>상품명:</p>
        <input type="text" id="modalProductName" name="name" style="width:100%;padding:8px;">

        <p>가격:</p>
        <input type="number" id="modalProductPrice" name="price" style="width:100%;padding:8px;">

        <p>재고:</p>
        <input type="number" id="modalProductStock" name="stock" style="width:100%;padding:8px;">

        <p>설명:</p>
        <textarea id="modalProductDesc" name="description" rows="10" style="width:100%;padding:8px;"></textarea>

        <p>현재 이미지:</p>
        <div id="currentImagesDisplay" style="display:flex;flex-wrap:wrap;gap:10px;margin-top:10px;border:1px solid #eee;padding:10px;"></div>

        <p>새 이미지 추가:</p>
        <input type="file" name="newProductImages" multiple style="width:100%;padding:8px;margin-bottom:10px;">

        <button type="button" id="detailUpdateSubmit" class="update" style="width:100%;">상세 정보 수정 및 이미지 관리</button>
      </form>
    </div>
  </div>
<script>
	document.addEventListener("DOMContentLoaded", () => {
	  // 1. 전체 선택
	  document.getElementById("checkAll").addEventListener("change", e => {
	    document.querySelectorAll(".rowCheck").forEach(cb => cb.checked = e.target.checked);
	  });
	
	  // 2. 개별 삭제 버튼 (AJAX)
	  document.querySelectorAll(".deleteBtn").forEach(btn => {
	    btn.addEventListener("click", () => {
	      const productId = btn.dataset.id;
	      if(confirm("[" + productId + "] 상품을 정말 삭제하시겠습니까? (복구 불가능)")) {
	        fetch("${ctp}/personal/admin/productService/productDelete", {
	          method: "POST",
	          headers: { "Content-Type": "application/x-www-form-urlencoded" },
	          body: "productId=" + productId
	        })
	        .then(res => { location.reload(); })
	        .catch(error => {
	          console.error("삭제 중 오류:", error);
	          alert("삭제 중 오류 발생");
	        });
	      }
	    });
	  });
	
	  // 3. 개별 수정 버튼 (AJAX)
	  document.querySelectorAll(".singleUpdateBtn").forEach(btn => {
	    btn.addEventListener("click", function() {
	      const row = this.closest('tr');
	      const productId = this.dataset.id;
	      const name = row.querySelector('.rowName').value;
	      const price = row.querySelector('.rowPrice').value;
	      const stock = row.querySelector('.rowStock').value;
	
	      if(confirm("[" + productId + "] 상품을 현재 입력된 값으로 수정하시겠습니까?")) {
	        fetch("${ctp}/personal/admin/productService/productUpdate", {
	          method: "POST",
	          headers: { "Content-Type": "application/x-www-form-urlencoded" },
	          body: "productId=" + productId + "&name=" + name + "&price=" + price + "&stock=" + stock
	        })
	        .then(res => { location.reload(); })
	        .catch(error => {
	          console.error("수정 중 오류:", error);
	          alert("수정 중 오류 발생");
	        });
	      }
	    });
	  });
	
	//4. 품절/재판매 토글 버튼 (AJAX)
	  document.querySelectorAll(".singleSoldoutBtn").forEach(function(btn) {
	    btn.addEventListener("click", function() {
	      const productId = this.dataset.id;
	      const currentStatus = parseInt(this.dataset.status);
	      const action = (currentStatus === 1) ? "품절" : "재판매";
	
	      if(confirm("[" + productId + "] 상품을 " + action + " 처리 하시겠습니까?")) {
	        fetch("${ctp}/personal/admin/productService/productSoldOut", {
	          method: "POST",
	          headers: { "Content-Type": "application/x-www-form-urlencoded" },
	          body: "productId=" + productId + "&status=" + currentStatus // 문자열 연결로 전달
	        })
	        .then(function(res) { location.reload(); })
	        .catch(function(error) {
	          console.error("처리 중 오류:", error);
	          alert("처리 중 오류 발생");
	        });
	      }
	    });
	  });
	
	  // 5. 상세 모달 열기
	  document.querySelectorAll(".detailModalBtn").forEach(btn => {
	    btn.addEventListener("click", () => showDetailModal(btn.dataset.id));
	  });
	
	  window.showDetailModal = function(productId) {
	    document.querySelectorAll(".temp-deleted-image").forEach(input => input.remove());
	
	    fetch("${ctp}/personal/admin/productService/productDetail?productId=" + productId)
	    .then(res => res.json())
	    .then(data => {
	      if(!data || !data.productId) return alert("상품 정보를 불러오지 못했습니다.");
	      document.getElementById("modalIdDisplay").textContent = data.productId;
	      document.getElementById("modalProductId").value = data.productId;
	      document.getElementById("modalProductName").value = data.name;
	      document.getElementById("modalProductPrice").value = data.price;
	      document.getElementById("modalProductStock").value = data.stock;
	      document.getElementById("modalProductDesc").value = data.description || "";
	
	      const imgBox = document.getElementById("currentImagesDisplay");
	      imgBox.innerHTML = "";
	
	      if(data.images && data.images.length > 0) {
	        data.images.forEach(img => {
	          const imgContainer = document.createElement("div");
	          const imgtag = document.createElement("img");
	          imgtag.src = "${ctp}/resources/data/product/" + img.storedName;
	          imgtag.alt = img.originalName;
	
	          const deleteBtn = document.createElement("button");
	          deleteBtn.textContent = "X";
	          deleteBtn.className = "delete-image-btn delete";
	          deleteBtn.dataset.imageId = img.imageId;
	
	          imgContainer.appendChild(imgtag);
	          imgContainer.appendChild(deleteBtn);
	          imgBox.appendChild(imgContainer);
	        });
	      } 
	      else {
	        imgBox.textContent = "등록된 이미지가 없습니다.";
	      }
	
	      document.getElementById("productDetailModal").style.display = "flex";
	
	      document.querySelectorAll(".delete-image-btn").forEach(delBtn => {
	        delBtn.addEventListener("click", function(e) {
	          e.preventDefault();
	          const imageId = this.dataset.imageId;
	          if(confirm("이 이미지를 삭제 목록에 추가하고 수정하시겠습니까?")) {
	            const input = document.createElement("input");
	            input.type = "hidden";
	            input.name = "deletedImageIds";
	            input.value = imageId;
	            input.classList.add("temp-deleted-image");
	            document.getElementById("detailUpdateForm").appendChild(input);
	
	            this.closest("div").classList.add("marked-for-delete"); // CSS에서 처리 가능하도록 클래스 추가
	            this.disabled = true;
	            alert("삭제 목록에 추가되었습니다. '상세 정보 수정' 시 반영됩니다.");
	          }
	        });
	      });
	    })
	    .catch(error => {
	      console.error("데이터 로드 오류:", error);
	      alert("데이터 로드 오류");
	    });
	  };
	
	  // 6. 모달 닫기
	  document.querySelector(".close-btn").addEventListener("click", () => {
	    document.getElementById("productDetailModal").style.display = "none";
	    document.querySelectorAll(".temp-deleted-image").forEach(input => input.remove());
	  });
	
	  // 7. 모달 내 상세 수정 AJAX 폼 전송
	  document.getElementById("detailUpdateSubmit").addEventListener("click", () => {
	    const form = document.getElementById("detailUpdateForm");
	    const formData = new FormData(form);
	
	    fetch(form.action, {
	      method: "POST",
	      body: formData
	    })
	    .then(res => res.json())
	    .then(data => {
	      if(data.success) {
	        alert(data.message);
	        location.reload();
	      } 
	      else {
	        alert("오류: " + data.message);
	      }
	    })
	    .catch(error => {
	      console.error("상세 수정 오류:", error);
	      alert("서버 통신 오류가 발생했습니다.");
	    });
	  });
	});
</script>
</body>
</html>