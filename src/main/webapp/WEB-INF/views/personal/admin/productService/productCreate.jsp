<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
  <link rel="stylesheet" href="${ctp}/resources/css/dropdown.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/productCreate.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>상품등록</title>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<jsp:include page="/WEB-INF/views/include/adminDrop.jsp" />
	<h2 style="text-align: center; margin-top: 30px">상품 등록</h2>
	
	<!-- 메세지 출력 -->
	<c:if test="${not empty msg}">
		<script>alert("${msg}");</script>
	</c:if>
	
	<form action="${ctp}/personal/admin/productService/productCreate" method="post" enctype="multipart/form-data">
		<table border="1" style="width: 90%; margin: 20px auto;">
			<tr>
				<th style="width: 200px;">상품 이미지</th>
				<td>
					<input type="file" name="productImage" id="productImage" multiple style="padding: 15px 30px;" />
					<div id="preview"></div>
				</td>
			</tr>
			
			<tr>
	      <th>카테고리</th>
	      <td><input type="text" name="category" required placeholder="예: 의류, 전자기기" style="padding: 15px 30px; width: 90%;"></td>
      </tr>
      <tr>
	      <th>상품명</th>
	      <td><input type="text" name="name" required style="padding: 15px 30px; width: 90%;"></td>
      </tr>
      <tr>
	      <th>가격 (￦)</th>
	      <td>
	        <input type='text' name='price' required placeholder='예: 12345.00' 
	               pattern="^\d+(\.\d{1,2})?$" title="소수점 두 자리까지 입력 가능합니다." style="padding: 15px 30px; width: 90%;">
	      </td>
      </tr>
      <tr>
	      <th>재고</th>
	      <td><input type='number' name='stock' required min="0" value="1" style="padding: 10px 30px; width: 90%;"></td>
      </tr>
      <tr>
	      <th>상품 설명</th>
	      <td>
	      	<textarea name='description' rows='20' style="width: 90%;"></textarea>
	      </td>
      </tr>
            
      <tr>
			  <td colspan="2">
			    <div class="left-btns">
			      <a href="${ctp}/personal/admin/adminMenu">돌아가기</a>
			      <a href="${ctp}/store/store">스토어 확인</a>
			      <a href="${ctp}/personal/admin/productService/productDelete">재고관리</a>
			    </div>
			    <div class="right-btns">
			      <button type="submit">상품 등록</button>
			      <button type="reset">초기화</button>
			    </div>
			  </td>
			</tr>
		</table>
	</form>
	<script>
		document.getElementById('productImage').addEventListener('change', function(e) {
			const preview = document.getElementById('preview');
			preview.innerHTML = ''; // 초기화
			Array.from(e.target.files).forEach(file => {
				if(!file.type.startsWith("image/")) return; // 이미지 아닌 건 무시
				const reader = new FileReader();
				reader.onload = function(ev) {
					const img = document.createElement("img");
					img.src = ev.target.result;
					img.style.width = "150px";
					img.style.margin = "10px";
					preview.appendChild(img);
				};
				reader.readAsDataURL(file);
			});
		});
	</script>
</body>
</html>
