<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<% pageContext.setAttribute("newLine", "\n"); %>

<%@ taglib prefix="fnc" uri="http://example.com/functions" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
 	<meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/streamingWatch.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
	<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
	<title>Streaming | 영상시청</title>
	
	
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	
	<div class="streaming-board">
	  <!-- 좌측: 영상 플레이어 -->
	  <div>
	    <iframe width="1000" height="750"
	            src="https://www.youtube.com/embed/${videoId}?autoplay=1"
	            frameborder="0"
	            allow="autoplay; encrypted-media"
	            allowfullscreen>
	    </iframe>
	  </div>
	  
	  <!-- 우측: 영상 정보 -->
	  <div style="max-width: 400px;">
	    <c:forEach var="video" items="${videoList}">
	      <c:if test="${video.videoId eq param.videoId}">
	        <h2>${video.title}</h2>
	        <p style="font-size: 1.1rem; margin-bottom: 10px;">🎤 ${video.channelTitle}</p>
	        <c:if test="${video.startTime != null}">
	          <p style="color: gray;">🕒 시작 시간: ${video.startTime}</p>
	        </c:if>
	        <c:if test="${video.publishedAt != null}">
	          <p style="color: gray;">📅 업로드일: ${video.publishedAt}</p>
	        </c:if>
	        <p style="margin-top: 30px; font-style: italic; color: #888;">
					  <c:choose>
					    <c:when test="${video.videoType eq 'LATEST'}">
					      ⏪ 다시보기 || 키리누키 영상입니다.
					    </c:when>
					    <c:when test="${video.videoType eq 'LIVE'}">
					      🔴 현재 실시간 방송 중입니다.
					    </c:when>
					    <c:otherwise>
					      ⏳ 방송 예정 혹은 준비 중입니다.
					    </c:otherwise>
					  </c:choose>
					</p>
					<!-- 같은 그룹의 다른 영상 -->
					<c:if test="${not empty relatedGroupVideos}">
					 <div class="related-videos">
					   <h3>🎥 같은 그룹의 다른 영상</h3>
					   <div class="related-grid">
					     <c:forEach var="v" items="${relatedGroupVideos}">
					       <div class="related-card">
					         <a href="${ctp}/streaming/watch?videoId=${v.videoId}">
					           <img src="https://img.youtube.com/vi/${v.videoId}/mqdefault.jpg" alt="${v.title}">
					         </a>
					         <p>${v.title}</p>
					       </div>
					     </c:forEach>
					   </div>
					 </div>
					</c:if>
	      </c:if>
	    </c:forEach>

			<!-- 뒤로가기 버튼 -->
			<div style="text-align: right; margin: 20px;">
			  <form action="${ctp}/streaming/streaming" method="get">
			    <button type="submit" style="padding: 8px 16px; background-color: #4CAF50; color: white; border: none; border-radius: 4px; cursor: pointer;">
			      뒤로가기
			    </button>
			  </form>
			</div>
	  </div>
	</div>
	
</body>
</html>
