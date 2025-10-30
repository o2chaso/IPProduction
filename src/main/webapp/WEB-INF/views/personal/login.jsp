<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="stylesheet" href="${ctp}/resources/css/login.css?ver=<%=System.currentTimeMillis()%>"/>
	<title>로그인</title>
	<script src="https://developers.kakao.com/sdk/js/kakao.js"></script>
	<script>
	 // 카카오 로그인(자바스크립트 앱키 등록)
	  window.Kakao.init("eef5a176266668e7ee0337a4532d724e");
	  
	  function kakaoLogin() {
	  	window.Kakao.Auth.login({
	  		scope: 'profile_nickname, account_email',
	  		success:function(autoObj) {
	  			console.log(Kakao.Auth.getAccessToken(), "정상 토큰 발급됨...");
	  			
	  			window.Kakao.API.request({
	  				url : '/v2/user/me',
	  				success:function(res) {
	  					const kakao_account = res.kakao_account;
	  					console.log(kakao_account);
	  					
	  					location.href = "${ctp}/personal/kakaoLogin?nickName="+kakao_account.profile.nickname+"&email="+kakao_account.email+"&accessToken="+Kakao.Auth.getAccessToken();
	  				}
	  			});
	  		}
	  	});
	  }
	</script>
</head>
<body>
  <header class="nav-fixed">
    <jsp:include page="/WEB-INF/views/include/nav.jsp" />
  </header>

  <!-- 본문: 네비 높이만큼 띄우고, 가운데 정렬 컨테이너 -->
  <main class="page">
    <div class="login-wrap">
      <div class="login-html">
        <label for="tab-1" class="tab">로그인</label>
        <form class="login-form" method="post">
          <div class="group">
            <label for="user" class="label">Name</label>
            <input id="user" name="mid" type="text" class="input" required>
          </div>
          <div class="group">
            <label for="pass" class="label">Password</label>
            <input id="pass" name="password" type="password" class="input" data-type="password" required>
          </div>
          <div class="group inline">
            <input id="check" type="checkbox" class="check" checked>
            <label for="check"><span class="icon"></span> Keep me Signed in</label>
          </div>
          <div class="group">
		      	<button type="submit" style="margin-bottom: 13px;" class="button">login In</button>
		      	<a href="javascript:kakaoLogin()" style="display: block; text-decoration: none; font-size: 13px;
		      	color: yellow; text-align: center;">
		      	<img src="${ctp}/resources/img/kakaologin.png" style="width: 23px; height: 23px" />
		      	</a>
          </div>
          <div class="hr"></div>
          <div class="foot-lnk">
            <a href="${ctp}/personal/join">회원가입</a><br/>
            <a href="#">아이디 / 비밀번호 찾기</a>
          </div>
        </form>
      </div>
    </div>
  </main>

</body>
</html>