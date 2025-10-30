<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html>
<head>

  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
   <link rel="stylesheet" href="${ctp}/resources/css/dropdown.css?ver=<%=System.currentTimeMillis()%>"/>
  <title>관리자 전용</title>
</head>
<body>
	<!-- 구성원 메뉴 -->
	<div style="width: 90%; margin: 0 auto; display: flex; justify-content: center; padding-top: 20px;">
		
		<!-- 조직원 메뉴 -->
		<div style="margin-right: 30px;">
		  <a href="${ctp}/personal/admin/memberService/memberSearch" class="nav__link">조직원 관리</a>
		</div>
		
		
		<!-- 회원 메뉴 -->
		<div class="nav__dropdown" style="margin-right: 30px;">
	    <button class="nav__dropbtn">회원관리 ▼</button>
	    <div class="nav__dropdown-content" >
	    	<a href="#">미구현</a>
	    	<a href="#">미구현</a>
	    	<a href="#">미구현</a>
	    	<a href="#">미구현</a>
	    </div>
	  </div>
		
		<!-- 상품 메뉴 -->
	  <div class="nav__dropdown" style="margin-right: 30px;">
	    <button class="nav__dropbtn">상품관리 ▼</button>
	    <div class="nav__dropdown-content">
	      <a href="${ctp}/">결제관리</a>
	      <a href="${ctp}/personal/admin/productService/productCreate">상품등록</a>
				<a href="${ctp}/personal/admin/productService/productDelete">재고관리</a>
	    </div>
	  </div>
	  
		<!-- 스트리밍 메뉴 -->
		<div style="margin-right: 30px;">
		  <a href="${ctp}/personal/admin/adminStreaming/addStreaming" class="nav__link">스트리밍 관리</a>
		</div>
		
		<!-- 고객센터 메뉴 -->
		<div class="nav__dropdown" style="margin-right: 30px;">
	    <button class="nav__dropbtn">고객센터 ▼</button>
	    <div class="nav__dropdown-content">
				<a href="${ctp}/">고객센터</a><br/>
				<a href="${ctp}/">문의내용</a><br/>
				<a href="${ctp}/">조회</a><br/>
				<hr/>
				<a href="${ctp}/">처리결과</a><br/>
	    </div>
	  </div>
  </div>
  

</body>
</html>