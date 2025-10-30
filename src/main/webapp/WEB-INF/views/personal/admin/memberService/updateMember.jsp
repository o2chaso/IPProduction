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
	<link rel="stylesheet" href="${ctp}/resources/css/updateMember.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>조직원관리-수정</title>

</head>
<body>
	<h2 style="text-align: center; margin-top: 30px">조직원 수정</h2>

	<form action="${ctp}/personal/admin/memberService/updateMember" method="post">
		<input type="hidden" name="idx" value="${member.idx}" />
		
		<label>아이디</label>
		<input type="text" name="mid" value="${member.mid}"/>
		
		<label>생년월일</label>
		<input type="date" name="birthDate" value="${member.birthDate != null ? fn:substring(member.birthDate, 0, 10) : ''}"/>
		
		<%-- 
		<label>비밀번호</label>
		<input type="password" name="password" value="${member.password}"/>
		
		<label>이메일</label>
		<input type="email" name="email" value="${member.email}" />
		
		<label>이름</label>
		<input type="text" name="name" value="${member.name}"/>
		
		<label>닉네임</label>
		<input type="text" name="nickname" value="${member.nickname != null ? member.nickname : ''}"/>

		
		
		<label>성별</label>
		<select name="gender">
			<option value="M">남</option>
			<option value="F">여</option>
		</select>

		<label>전화번호</label>
		<input type="text" name="phoneNumber" value="${member.phoneNumber}"/>
		
		<label>주소</label>
		<input type="text" name="address" value="${member.address != null ? member.address : ''}"/>
		
		<label>가입일(입사일)</label>
		<input type="text" name="regDate" value="${member.regDate != null ? fn:substring(member.regDate, 0, 10) : ''}" readonly />
		
		<label>수정일</label>
		<input type="text" name="modDate" value="${member.modDate != null ? fn:substring(member.modDate, 0, 10) : ''}" readonly />
		
		--%>
		<label>상태</label>
		<select name="status">
			<option value="3">활성</option>
			<option value="0">퇴사</option>
		</select>
		
		<label>직책/직워</label>
		<select name="roles">
		  <option value="ROLE_ADMIN"        ${fn:contains(member.roles, 'ROLE_ADMIN') ? 'selected' : ''}>운영자</option>
		  <option value="ROLE_MANAGER"      ${fn:contains(member.roles, 'ROLE_MANAGER') ? 'selected' : ''}>운영진</option>
		  <option value="ROLE_SUB_MANAGER"  ${fn:contains(member.roles, 'ROLE_SUB_MANAGER') ? 'selected' : ''}>매니저</option>
		  <option value="ROLE_HR"           ${fn:contains(member.roles, 'ROLE_HR') ? 'selected' : ''}>인사과</option>
		  <option value="ROLE_HR_MANAGER"   ${fn:contains(member.roles, 'ROLE_HR_MANAGER') ? 'selected' : ''}>HR관리자</option>
		  <option value="ROLE_PAYROLL"      ${fn:contains(member.roles, 'ROLE_PAYROLL') ? 'selected' : ''}>급여담당자</option>
		  <option value="ROLE_FINANCE"      ${fn:contains(member.roles, 'ROLE_FINANCE') ? 'selected' : ''}>재무담당자</option>
		  <option value="ROLE_ACCOUNTING"   ${fn:contains(member.roles, 'ROLE_ACCOUNTING') ? 'selected' : ''}>회계담당자</option>
		</select>
		
		<button type="submit">저장</button>
	</form>
	<c:if test="${not empty msg}">
		<script>
			alert("${msg}");
			// 등록이 성공적으로 수행되면 부모창 새로고침
			if(window.opener && !window.opener.closed) {
				window.opener.location.reload();
			}
			// 팝업창 닫기
			window.close();
		</script>
	</c:if>
</body>
</html>
