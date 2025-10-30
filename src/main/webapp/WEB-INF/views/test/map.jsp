<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
	<meta charset="utf-8"/>
	<link rel="stylesheet" href="ctp/resources/css/card.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>Map</title>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<div id="map" style="width: 90%;height:400px; margin-left: 20px"></div>
	<script type="text/javascript" src="//dapi.kakao.com/v2/maps/sdk.js?appkey=eef5a176266668e7ee0337a4532d724e"></script>
	<script>
		var container = document.getElementById('map');
		var options = {
			center: new kakao.maps.LatLng(33.450701, 126.570667),
			level: 3
		};

		var map = new kakao.maps.Map(container, options);
	</script>
	
	<a href="${ctp}/test/kakaoMenu">카카오 메뉴</a>
	
	
	
</body>
</html>
