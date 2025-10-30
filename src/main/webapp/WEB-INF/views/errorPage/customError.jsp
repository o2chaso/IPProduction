<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}"/>
<html>
<head>
	<link rel="stylesheet" href="ctp/resources/css/card.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>Error Page</title>
	<style>
		body {
		  background: #0d1117;
		  color: #fff;
		  text-align: center;
		  font-family: "Noto Sans KR", sans-serif;
		  display: flex;
		  flex-direction: column;
		  justify-content: center;
		  justify-content: center; /* 세로 중앙 정렬 */
		  align-items: center;     /* 가로 중앙 정렬 */
		  height: 100vh;
		}
		img {
		  max-width: 400px;
		  margin-bottom: 30px;
		}
		h1 {
		  font-size: 2rem;
		  margin-bottom: 10px;
		}
		a {
		  color: #58a6ff;
		  text-decoration: none;
		  font-weight: bold;
		}
		a:hover {
		  text-decoration: underline;
		}
	</style>
</head>
<body>
  <c:choose>
    <c:when test="${errorCode == 404}">
      <img src="${ctp}/resources/img/error404.png" alt="404">
      <h1>페이지를 찾을 수 없습니다.</h1>
      <p>요청하신 페이지가 존재하지 않거나 삭제되었습니다.</p>
    </c:when>
    <c:otherwise>
      <img src="${ctp}/resources/img/error500.jpg" alt="500">
      <h1>서버 오류가 발생했습니다.</h1>
      <p>잠시 후 다시 시도해주세요.</p>
    </c:otherwise>
  </c:choose>
  <p><a href="${ctp}/">홈으로 돌아가기</a></p>
</body>
</html>
