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
  <link rel="stylesheet" href="${ctp}/resources/css/memberSearch.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>조직원관리-조회/추가</title>
  <script>
  	function addMember() {
			window.open(
				'${ctp}/personal/admin/memberService/addMember',
				'addMember',
				'width=600, height=700,top=150,left=400,scrollbars=yes'
			);
		}
  	
  	function updateMember(idx) {
			window.open(
				'${ctp}/personal/admin/memberService/updateMember?idx=' + idx,
				'updateMember',
				'width=600, height=700,top=150,left=400,scrollbars=yes'
			);
		}
  </script>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<jsp:include page="/WEB-INF/views/include/adminDrop.jsp" />
	<!-- 메세지 출력 -->
	<c:if test="${not empty msg}">
		<script>alert("${msg}");</script>
	</c:if>
	
	<h2>조직원 조회</h2>
	
	<!-- 상단 버튼 -->
	<div class="info">
		<form>
			<div>
				<button type="button" onclick="addMember()">추가</button>
		  	<a href="${ctp}/personal/admin/adminMenu">돌아가기</a>
			</div>
		</form>
	</div>
	
	<table>
	  <tr>
	    <th>구성원</th>
	    <th>이름</th>
	    <th>이메일</th>
	    <th>아이디</th>
	    <th>생년월일</th>
	    <th>가입일(입사일)</th>
	    <th>직책/직위(권한)</th>
	    <th>전화번호</th>
	    <th>성별</th>
	    <th>상태</th>
	    <th>비고</th>
	  </tr>
	  
	  <!-- 더 자세한 정보는 클릭 시 확인할 수 있음. 그때는 그냥 DB 컬럼 싹다 불러오면 될 긋 -->
	  <c:forEach var="p" items="${members}">
		  <tr>
		  	<!-- 사진 
		  	프로필 이미지를 가져오면 될 듯 / 혹은 관리자가 넣어줄 수 있는 방식 
		  	-->
		  	<td>
		  		<c:choose>
		  			<c:when test="${not empty p.profileImage}">
		  				<img src="${ctp}${p.profileImage}" />
		  			</c:when>
		  			<c:otherwise>
		  				<img src="${ctp}/resources/img/profile/default.png" />
		  			</c:otherwise>
		  		</c:choose>
		  	</td>
		  	
		  	<td>${p.name}</td>
		  	<td>${p.email}</td>
		  	<td>${p.mid}</td>
		  	<!-- LocalDate Type -->
		  	<td>${p.birthDate}</td>
		  	<td>${p.regDate}</td>
		  	<td>${p.provider}</td>
		  	<td>${p.phoneNumber}</td>
		  	<td>
			  	<c:choose>
			  		<c:when test="${p.gender == 'M'}">남</c:when>
			  		<c:when test="${p.gender == 'F'}">여</c:when>
			  		<c:otherwise>기타</c:otherwise>
			  	</c:choose>
		  	</td>
		  	<td>
		  		<c:choose>
			  		<c:when test="${p.status > 1}">활성</c:when>
			  		<c:otherwise>비활성</c:otherwise>
			  	</c:choose>
		  	</td>
		  	
		  	<td>
		  		<button type="button" onclick="updateMember(${p.idx})">수정</button>
		  	</td>
		  </tr>
	  </c:forEach>
	</table>
</body>
</html>
