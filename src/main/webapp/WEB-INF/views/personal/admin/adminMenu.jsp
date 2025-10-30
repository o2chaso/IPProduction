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
  <link rel="stylesheet" href="${ctp}/resources/css/adminMenu.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>관리자 전용</title>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	<jsp:include page="/WEB-INF/views/include/adminDrop.jsp" /> 

		<div class="card-container" style="margin-top: 100px;">
	  	<!-- 스케줄러 로그 -->
			<div class="info-card">
			  <h3>스케줄러 로그</h3>
			  <p>마지막 실행: 
			    <span class="highlight">
			      <fmt:formatDate value="${logList[0].executedAt}" pattern="yyyy-MM-dd HH:mm:ss"/>
			    </span>
			  </p>
			  <p>성공: <span class="success">${logList[0].successCount}</span> / 실패: <span class="fail">${logList[0].failCount}</span></p>
			  <p>상태: <span class="highlight">정상 동작 중</span></p>
			  <button>상세 보기</button>
			</div>
			<!-- 스트리머 보드 -->
			<div class="info-card streamer-card">
			  <h3 class="card-title">📺 등록된 스트리머</h3>
			  <div class="card-stats">
			    <p><span class="label">총 채널 수</span> <span class="value highlight">${streamingCnt}</span></p>
			    <c:forEach var="entry" items="${groupCnt}">
			      <p>
			        <span class="label">${entry.key} 그룹</span> 
			        <span class="value group">${entry.value}명</span>
			      </p>
			    </c:forEach>
			    <p><span class="label">전체 영상 수</span> <span class="value">${videoCnt}</span></p>
			    <p><span class="label">LIVE 방송 중</span> <span class="value live">${liveStreamingCnt}</span></p>
			  </div>
			  <a href="${ctp}/personal/admin/adminStreaming/addStreaming">관리하기</a>
			</div>
	</div>	
  
  
</body>
</html>