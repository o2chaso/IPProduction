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
	<link rel="stylesheet" href="${ctp}/resources/css/addMember.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>조직원관리-추가</title>
</head>
<body>
	<h2 style="text-align: center; margin-top: 30px">조직원 신규 등록</h2>

	<form action="${ctp}/personal/admin/memberService/addMemberOk" method="post">
		<table>
			<tr>
				<th>아이디</th>
				<td><input type="text" name="mid" required /></td>
			</tr>
			<tr>
				<th>비밀번호</th>
				<td><input type="password" name="password" required /></td>
			</tr>
			<tr>
				<th>이름</th>
				<td><input type="text" name="name" required /></td>
			</tr>
			<tr>
				<th>이메일</th>
				<td><input type="email" name="email" required /></td>
			</tr>
			<tr>
				<th>생년월일</th>
				<td><input type="date" name="birthDate" required /></td>
			</tr>
			<tr>
				<th>전화번호</th>
				<td><input type="text" name="phoneNumber" required /></td>
			</tr>
			<tr>
				<th>성별</th>
				<td>
					<select name="gender">
						<option value="M">남</option>
						<option value="F">여</option>
					</select>
				</td>
			</tr>
			<tr>
				<th>직책(권한)</th>
				<td>
					<select name="role">
						<option value="ROLE_ADMIN">운영자</option>
						<option value="ROLE_MANAGER">운영진</option>
						<option value="ROLE_SUB_MANAGER">매니저</option>
						<option value="ROLE_HR">인사과</option>
						<option value="ROLE_HR_MANAGER">HR관리자</option>
						<option value="ROLE_PAYROLL">급여담당자</option>
						<option value="ROLE_FINANCE">재무담당자</option>
						<option value="ROLE_ACCOUNTING">회계담당자</option>
					</select>
				</td>
			</tr>
		</table>
		<div class="btns">
			<button type="submit">등록</button>
			<button type="button" onclick="window.close()">취소</button>
		</div>
	</form>
	
	<c:if test="${not empty msg}">
		<script>
			alert("${msg}");
			// 등록이 성공적으로 수행되면 부모창 새로고침
			if(window.opener && window.opener.closed) {
				window.opener.location.reload();
			}
			// 팝업창 닫기
			window.close();
		</script>
	</c:if>
</body>
</html>
