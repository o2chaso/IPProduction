<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" 
  	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css?ver=<%=System.currentTimeMillis()%>">
  <link rel="stylesheet" href="${ctp}/resources/css/dropdown.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/addStreaming.css?ver=<%=System.currentTimeMillis()%>"/>
  <link rel="stylesheet" href="${ctp}/resources/css/nav.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>Streaming 관리</title>
	<script>
		function filterByGroup(group) {
	 	 const cards = document.querySelectorAll('.creator-table tbody tr');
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
	<jsp:include page="/WEB-INF/views/include/adminDrop.jsp" />
	<h2 style="text-align: center; margin-top: 30px">크리에이터 관리</h2>

  <c:choose>
    <c:when test="${empty apiKey}">
      <div class="creator-admin-container">
        <div class="api-key-form">
          <h3>API 키를 등록해주세요</h3>
          <form action="${ctp}/personal/admin/adminStreaming/setKey" method="post">
            <label>API KEY</label>
            <input type="text" name="myAPIKey" placeholder="YouTube API Key 입력" required />
            <button type="submit">등록</button>
          </form>
        </div>
      </div>
    </c:when>

    <c:otherwise>
      <div class="creator-admin-container">
        <!-- 왼쪽: API 키 관리 -->
        <div class="api-key-form">
          <div class="current-key">
            <b>현재 등록된 API 키:</b>
            <br/> ${apiKey}
          </div>
          <form action="${ctp}/personal/admin/adminStreaming/setKey" method="post">
            <label>새 API KEY</label>
            <input type="text" name="myAPIKey" placeholder="새 YouTube API Key 입력" required />
            <button type="submit" style="margin-bottom: 15px;">수정</button>
            <div style="font-size: 14px; text-align: left;">
	            <span>크리에이터 등록이 안될 때 아래 키를 돌려쓰세요</span><br/>
	            <span>예비 Key: AIzaSyDHCSD6CDJ8GHrxFkPpMarL6ru9ZJSCyrE</span><br/>
	            <span>예비 Key: AIzaSyBPpuJsflFWQO0vQDmMMVS-E0vJEX_ghk0</span><br/>
	            <span>예비 Key: AIzaSyCbwFI1YbtHc898jTVKm3lxJeAiWDfyaRY</span><br/>
	            <span>예비 Key: AIzaSyBayeEfVotaFrkJJyBXE8-TNGauuTUqSxs</span>
            </div>
          </form>
        </div>

        <!-- 오른쪽: 크리에이터 등록 -->
        <form class="form-section" action="${ctp}/personal/admin/adminStreaming/addStreaming" method="post">
          <div>
            <label>그룹 선택</label>
            <select name="groupType" required>
              <option value="STELLIVE">STELLIVE</option>
              <option value="VSPO">VSPO</option>
              <option value="ETC">기타</option>
            </select>
          </div>
          <div>
            <label>채널 ID</label>
            <input type="text" name="channelId" required />
          </div>
          <div>
            <label>크리에이터 이름</label>
            <input type="text" name="addChannelTitle" />
          </div>
          <div style="text-align:center; margin-bottom: 40px;">
            <button type="submit">등록</button>
          </div>
        </form>
        <div>
        	<a href="${ctp}/personal/admin/adminMenu">돌아가기</a><br/>
	        <a href="${ctp}/streaming/streaming">방송가기</a>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
	<br/>
	<br/>
	<!-- 카테고리 버튼 -->
	<div class="filter-buttons" style="margin: 10px 0; text-align: center;">
	  <button onclick="filterByGroup('ALL')">전체</button>
	  <button onclick="filterByGroup('VSPO')">VSPO!</button>
	  <button onclick="filterByGroup('STELLIVE')">STELLIVE</button>
	  <button onclick="filterByGroup('HOLOLIVE')">HOLOLIVE</button>
	</div>
	
  <!-- 리스트 -->
  <table class="creator-table">
    <thead>
      <tr>
        <th>소속</th>
        <th>이름</th>
        <th>채널 ID</th>
        <th>관리</th>
      </tr>
    </thead>
    <tbody>
		  <c:forEach var="ch" items="${channelList}">
		    <c:if test="${ch.videoId == null}">
		      <tr data-group="${ch.groupType}">
		        <td>${ch.groupType}</td>
		        <td>${ch.addChannelTitle}</td>
		        <td>${ch.channelId}</td>
		        <td>
		          <form action="${ctp}/personal/admin/adminStreaming/delete" method="post" style="margin:0;">
		            <input type="hidden" name="channelId" value="${ch.channelId}" />
		            <button type="submit">삭제</button>
		          </form>
		        </td>
		      </tr>
		    </c:if>
		  </c:forEach>
    </tbody>
  </table>


	<!-- 메세지 출력 -->
	<c:if test="${not empty msg}">
		<script>alert("${msg}");</script>
	</c:if>
	
</body>
</html>
