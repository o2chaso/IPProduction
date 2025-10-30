<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
	<link rel="stylesheet" href="ctp/resources/css/card.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>Home</title>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	
</body>
</html>
