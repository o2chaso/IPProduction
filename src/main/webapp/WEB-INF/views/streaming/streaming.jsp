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
  <link rel="stylesheet" href="${ctp}/resources/css/streaming.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
	<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
	<title>Streaming | Live Board</title>
	<script>
	  function replaceWithPlayer(img, videoId) {
	    const iframe = document.createElement('iframe');
	    iframe.width = img.width;
	    iframe.height = img.height;
	    iframe.src = `https://www.youtube.com/embed/${videoId}?autoplay=1`;
	    iframe.frameBorder = 0;
	    iframe.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture";
	    iframe.allowFullscreen = true;
	
	    img.parentNode.replaceChild(iframe, img);
	  }
	  
	  function filterByGroup(group) {
	    const cards = document.querySelectorAll('.video-card');
	    cards.forEach(card => {
	      const groupType = card.getAttribute('data-group');
	      if(group === 'ALL' || group === groupType) {card.style.display = '';} 
	      else {card.style.display = 'none';}
	    });
	    const buttons = document.querySelectorAll('.filter-buttons button');
	    buttons.forEach(btn => btn.classList.remove('active'));

	    const clicked = Array.from(buttons).find(btn => btn.textContent.includes(group));
	    if(clicked) clicked.classList.add('active');
	  }
	</script>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	
	<!-- 카테고리 버튼 -->
	<div class="filter-buttons" style="margin: 10px 0; text-align: center;">
	  <button onclick="filterByGroup('ALL')">전체</button>
	  <button onclick="filterByGroup('VSPO')">VSPO!</button>
	  <button onclick="filterByGroup('STELLIVE')">STELLIVE</button>
	</div>
	
	<div>${video.groupType}</div>
	<!-- LIVE 방송 중 -->
	<h2 class="section-title">🔴 실시간 방송</h2>
	<div class="video-grid">
	  <c:set var="liveCount" value="0" />
	
	  <c:forEach var="video" items="${videoList}">
	    <c:if test="${video.videoType eq 'LIVE'}">
	      <c:set var="liveCount" value="${liveCount + 1}" />
	      <div class="video-card live" data-group="${video.groupType}">
	        <a href="${ctp}/streaming/watch?videoId=${video.videoId}">
					  <img src="https://img.youtube.com/vi/${video.videoId}/mqdefault.jpg" class="video-thumb" />
					</a>
	        <div class="badge">LIVE</div>
	        <div class="video-info">
	          <h3>${video.title}</h3>
	          <div class="channel">${video.channelTitle}</div>
	          <c:if test="${video.startTime != null}">
	            <div class="time">🕒 ${fn:substring(video.startTime, 0, 16)}</div>
	          </c:if>
	        </div>
	      </div>
	    </c:if>
	  </c:forEach>
	
	  <!-- 방송이 없을 때 표시 -->
	  <c:if test="${liveCount == 0}">
	    <div style="text-align:center; width:100%; margin:30px 0; color:#888; font-size:1.1rem;">
	      🔕 현재 방송 중인 크리에이터가 없습니다.
	    </div>
	  </c:if>
	</div>
		
	<!-- 방송 예정 -->
	<h2 class="section-title">🕘 방송 예정</h2>
	<div class="video-grid">
		<c:set var="upcomingCount" value="0" />
	  <c:forEach var="video" items="${videoList}">
	    <c:if test="${video.videoType eq 'UPCOMING'}">
	   		<c:set var="upcomingCount" value="${upcomingCount + 1}" />
	      <div class="video-card upcoming" data-group="${video.groupType}">
	        <a href="${ctp}/streaming/watch?videoId=${video.videoId}">
					  <img src="https://img.youtube.com/vi/${video.videoId}/mqdefault.jpg" class="video-thumb" />
					</a>
	        <div class="badge">UPCOMING</div>
	        <div class="video-info">
	          <h3>${video.title}</h3>
	          <div class="channel">${video.channelTitle}</div>
	          <c:if test="${video.startTime != null}">
	            <div class="time">🕒 ${fn:substring(video.startTime, 0, 16)}</div>
	          </c:if>
	        </div>
	      </div>
	    </c:if>
	  </c:forEach>
	</div>
	
	<!-- 최근 업로드 -->
	<h2 class="section-title">🆕 최근 업로드</h2>
	<div class="video-grid">
	  <c:forEach var="video" items="${videoList}">
	    <c:if test="${video.videoType eq 'LATEST'}">
	      <div class="video-card latest" data-group="${video.groupType}">
	        <a href="${ctp}/streaming/watch?videoId=${video.videoId}">
					  <img src="https://img.youtube.com/vi/${video.videoId}/mqdefault.jpg" class="video-thumb" />
					</a>
	        <div class="badge">최신영상</div>
	        <div class="video-info">
	          <h3>${video.title}</h3>
	          <div class="channel">${video.channelTitle}</div>
	          <c:if test="${video.publishedAt != null}">
	          	<div class="time">🕒 ${fn:substring(video.publishedAt, 0, 16)}</div>
	          </c:if>
	        </div>
	      </div>
	    </c:if>
	  </c:forEach>
	</div>
	
</body>
</html>
