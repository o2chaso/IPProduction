<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Test List</title>
  <style>
	.user-table {
	  margin: 20px auto;       /* 테이블 자체를 가로 중앙 */
	  border-collapse: collapse;
	  text-align: center;      /* 셀 안 텍스트 가로 중앙 */
	}
	.user-table th, .user-table td {
	  padding: 8px 12px;
	  vertical-align: middle;  /* 셀 텍스트 세로 중앙 */
	}
	.title-center {
  	text-align: center;
	}
</style>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
  <h2 style="text-align:center;">회원 전체 목록 (권한 포함)</h2>
  <form action="${ctp}/personal/admin/productService/productBulkUpdate" method="post">
  <table>
    <tr>
      <th>선택</th>
      <th>이미지</th>
      <th>상품명</th>
      <th>가 격</th>
      <th>재 고</th>
      <th>판매수</th>
      <th>매출액</th>
    </tr>
    
    <c:forEach var="p" items="${products}" varStatus="st">
      <tr>
        <!-- 체크박스 -->
        <td>
          <input type="checkbox" name="selectedIds" value="${p.productId}" />
        </td>
        
        <td>
          <c:choose>
            <c:when test="${not empty p.images}">
              <img src="${ctp}/resources/data/product/${p.images[0].storedName}" width="80" height="80"/>
            </c:when>
            <c:otherwise>
              <img src="${ctp}/resources/data/product/default.jpg" width="80" height="80"/>
            </c:otherwise>
          </c:choose>
        </td>

        <!-- 수정 가능 필드 -->
        <td><input type="text" name="name_${p.productId}" value="${p.name}" style="width:120px;"/></td>
        <td><input type="number" name="price_${p.productId}" value="${p.price}" style="width:80px;"/></td>
        <td><input type="number" name="stock_${p.productId}" value="${p.stock}" style="width:60px;"/></td>

        <!-- 수정 불가 필드 -->
        <td>${p.totalSales}</td>
        <td>${p.totalAmount} 원</td>
      </tr>
    </c:forEach>
  </table>
  
  <!-- 전체 수정 버튼 -->
  <div style="text-align:center; margin-top:15px;">
    <button type="submit" class="update">선택 상품 수정</button>
  </div>
</form>
  
  
  
  
  
  
  
  
  
  
  
  
  <table border="1" class="user-table">
	  <tr>
	    <th>ID</th>
	    <th>아이디</th>
	    <th>이메일</th>
	    <th>이름</th>
	    <th>상태</th>
	    <th>권한</th>
	  </tr>
	  <c:forEach var="user" items="${userList}">
	    <tr>
	      <td>${user.idx}</td>
	      <td>${user.mid}</td>
	      <td>${user.email}</td>
	      <td>${user.name}</td>
	      <c:choose>
	      	<c:when test="${user.status == 1}">
	      		<td style="color: blue;">활동중</td>
	      	</c:when>
	      	<c:when test="${user.status == 0}">
	      		<td style="color: red;">탈퇴신청</td>
	      	</c:when>
	      	<c:otherwise>
	      		<td style="color: orange;">알 수 없음</td>
	      	</c:otherwise>
	      </c:choose>
	      <td>${user.roleName}</td>
	    </tr>
	  </c:forEach>
	</table>
</body>
</html>















