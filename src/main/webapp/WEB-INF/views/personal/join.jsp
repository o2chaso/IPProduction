<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<c:set var="ctp" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="stylesheet" href="${ctp}/resources/css/join.css?ver=<%=System.currentTimeMillis()%>"/>
	<script src="//t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script> <!-- 다음 API 객체 -->
	<title>회원가입</title>
	<script>
		'use strict';
		let isIdCheck				= false;
		let isNickNameCheck	= false;
		let isEmailCheck		= null;	 // 이메일 중복 확인 전에는 'null'로 간주
		let isEmailVerified = false; // 이메일 인증 여부
		
		function execDaumPostcode() {
    	new daum.Postcode({
      	oncomplete: function(data) {
	      	addresshide(data);
	        // 팝업에서 검색결과 항목을 클릭했을때 실행할 코드를 작성하는 부분.
1	        // 각 주소의 노출 규칙에 따라 주소를 조합한다.
	        // 내려오는 변수가 값이 없는 경우엔 공백('')값을 가지므로, 이를 참고하여 분기 한다.
	        var addr = ''; // 주소 변수
	        var extraAddr = ''; // 참고항목 변수
	        //사용자가 선택한 주소 타입에 따라 해당 주소 값을 가져온다.
	        if (data.userSelectedType === 'R') { // 사용자가 도로명 주소를 선택했을 경우
	            addr = data.roadAddress;
	        } 
	        else {
	        	// 사용자가 지번 주소를 선택했을 경우(J)
	        	addr = data.jibunAddress;
	        }
	        // 사용자가 선택한 주소가 도로명 타입일때 참고항목을 조합한다.
	        if(data.userSelectedType === 'R'){
		        // 법정동명이 있을 경우 추가한다. (법정리는 제외)
		        // 법정동의 경우 마지막 문자가 "동/로/가"로 끝난다.
		        if(data.bname !== '' && /[동|로|가]$/g.test(data.bname)){
		        	extraAddr += data.bname;
		        }
		        // 건물명이 있고, 공동주택일 경우 추가한다.
		        if(data.buildingName !== '' && data.apartment === 'Y'){
		        	extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
		        }
		        // 표시할 참고항목이 있을 경우, 괄호까지 추가한 최종 문자열을 만든다.
		        if(extraAddr !== ''){
		        	extraAddr = ' (' + extraAddr + ')';
		        }
		        // 조합된 참고항목을 해당 필드에 넣는다.
		        document.getElementById("extraAddress").value = extraAddr;
        	}
	        else {
	        	document.getElementById("extraAddress").value = '';
	        }
         // 우편번호와 주소 정보를 해당 필드에 넣는다.
         document.getElementById('postcode').value = data.zonecode;
         document.getElementById("address").value = addr;
         // 커서를 상세주소 필드로 이동한다.
         document.getElementById("detailAddress").focus();
      	}
    	}).open();
	  }
		function addresshide(data) {
		  const postcodeEl = document.getElementById("postcode");
		  const addressEl  = document.getElementById("address");
		  const detailEl   = document.getElementById("detailAddress");
		  const extraEl    = document.getElementById("extraAddress");
			// 공통: 우편번호
			postcodeEl.value = data.zonecode || "";
		  // userSelectedType : 카카오 API 조건 키
		  if (data.userSelectedType === 'R') {
		    // 도로명
		    addressEl.value = data.roadAddress || "";
		    // 참고항목 구성(있을 때만 보이기)
		    let extra = "";
		    if (data.bname && /[동|로|가]$/.test(data.bname)) extra += data.bname;
		    if (data.buildingName && data.apartment === 'Y') extra += (extra ? ", " : "") + data.buildingName;
		    extraEl.value = extra;
		    extraEl.style.display = extra ? "block" : "none";
		    // 참고주소는 사용자가 입력해야 하므로 항상 보여줌(도로명일 때)
		    detailEl.value = "";
		    detailEl.style.display = "block";
		    detailEl.focus();
		  } 
		  else {
		    // 지번
		    addressEl.value = data.jibunAddress || "";
		    // 상세주소 숨김
		    extraEl.value = "";
		    extraEl.style.display = "none";
		  }
		  // 주소 영역 열기
		  document.getElementById("addresshide").style.display = "block";
		}
		
		// fath를 이용한 비동기식 처리(이메일 요청)
		// 이메일 인증(전송)
		function sendCode() {
			const email = document.getElementById('email').value;	
			const msgEl = document.getElementById('verifyMsg');	
			// 이메일 입력 필드가 비어있는지 확인
			if(!email) {
				msgEl.textContent = '이메일을 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			if(isEmailCheck === null) {
				alert('이메일 중복확인 버튼을 눌러주세요');
				return ;
			}
			if(isEmailCheck === true) {
				alert('이미 사용 중인 이메일은 인증할 수 없습니다');
				return ;
			}
			// 이메일 프론트 정규식 검사
			const emailReg = /^[a-zA-Z0-9._-]+@[a-zA-Z0-9._-]+\.[a-zA-Z]{2,4}/;
			if(!emailReg.test(email)) {
				msgEl.textContent = '올바른 이메일 형식을 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			msgEl.textContent = '인증번호를 발송 중입니다.....';
			msgEl.style.color = 'gray';
			// 서버로 Ajax 요청
			fetch('${ctp}/personal/sendCode', {
				method	: 'post',
				headers: {
					'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
				},
				body: 'email=' + encodeURIComponent(email)
			})
			.then(response => response.text())
		  .then(result => {
        if(result.trim() === 'success') {
	        msgEl.textContent = '인증번호가 발송되었습니다.';
	        msgEl.style.color = 'green';
	        // 이메일 전송 성공 시 인증번호 입력칸 보이기
	        document.getElementById('verificationGroup').style.display = 'flex';
        } 
        else if(result.trim() === 'duplicate') {
        	msgEl.textContent = '이미 사용 중인 이메일입니다.';
 	        msgEl.style.color = 'red';
        }
        else {
	        msgEl.textContent = '이메일 발송에 실패했습니다.';
	        msgEl.style.color = 'red';
        }
		  })
			.catch(error => {
				console.error('Error: ', error);
				msgEl.textContent = '통신 중 오류가 발생했습니다.';
		    msgEl.style.color = 'red';
			});
		}
		
		// 이메일 인증(확인)
		function emailCheck() {
			const verificationCode = document.getElementById('verificationCode').value;	
			const msgEl = document.getElementById('verifyMsg');	
			
			isEmailVerified = false;
			
			// 이메일 입력 필드가 비어있는지 확인
			if(!verificationCode) {
				msgEl.textContent = '인증번호를 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			
			// 서버로 Ajax 요청(인증번호 확인)
			fetch('${ctp}/personal/emailCheck', {
				method	: 'post',
				headers: {
					'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
				},
				body: 'code=' + encodeURIComponent(verificationCode)
			})
			.then(response => response.text())
			.then(result => {
				if(result == 'success') {
					msgEl.textContent = '인증되었습니다';
					msgEl.style.color = 'green';
					// 인증 완료되면 입력 필드를 비활성화 (수정 방지)
					document.getElementById('email').readOnly = true;
					document.getElementById('verificationCode').readOnly = true;
					document.getElementById('verificationGroup').style.display = 'none'; // 인증폼 숨김
					document.getElementById('emailChecks').value = "true";
					
					isEmailVerified = true;
				}
				else if(result == 'expired') {
					msgEl.textContent = '인증시간이 만료되었습니다. 다시 시도해주세요';
					msgEl.style.color = 'red';
				}
				else {
					msgEl.textContent = '인증번호가 일치하지 않습니다';
					msgEl.style.color = 'red';
				}
			})
			.catch(error => {
				console.error('Error: ', error);
				msgEl.textContent = '통신 중 오류가 발생했습니다.';
		    msgEl.style.color = 'red';
			});
		}
		
		// NickName 중복 Check
		function nickNameCheck() {
			const nickname = document.getElementById('nickname').value;	
			const msgEl = document.getElementById('nickMsg');	
			
			isNickNameCheck = false;
			
			// 닉네임 입력 필드가 비어있는지 확인
			if(!nickname) {
				msgEl.textContent = '닉네임을 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			// 서버로 Ajax 요청
			fetch('${ctp}/personal/nickNameCheck?nickname=' + encodeURIComponent(nickname), {
				method	: 'get',
				headers: {
					'Content-Type': 'application/json'
				},
			})
			.then(response => response.json())
			.then(result => {
				if(result.isDuplicate) {
					msgEl.textContent = '이미 사용 중인 닉네임입니다';
					msgEl.style.color = 'red';
					isNickNameCheck = false;
				}
				else {
					msgEl.textContent = '사용가능한 닉네임입니다';
					msgEl.style.color = 'green';
					isNickNameCheck = true;
				}
			})
			.catch(error => {
				console.error('Error: ', error);
				msgEl.textContent = '통신 중 오류가 발생했습니다.';
		    msgEl.style.color = 'red';
			});
		}
		
		// Email 중복 Check
		function checkEmail() {
			const email = document.getElementById('email').value;	
			const msgEl = document.getElementById('eMsg');	
			
			isEmailCheck = false;
			
			// 이메일 입력 필드가 비어있는지 확인
			if(!email) {
				msgEl.textContent = '이메일을 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			// 이메일 프론트 정규식 검사
			const emailReg = /^[a-zA-Z0-9._-]+@[a-zA-Z0-9._-]+\.[a-zA-Z]{2,4}/;
			if(!emailReg.test(email)) {
				msgEl.textContent = '올바른 이메일 형식을 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			// 서버로 Ajax 요청
			fetch('${ctp}/personal/checkEmail?email=' + encodeURIComponent(email), {
				method	: 'get',
				headers: {
					'Content-Type': 'application/json'
				},
			})
			.then(response => response.json())
			.then(result => {
				if(result.isDuplicate) {
					msgEl.textContent = '이미 사용 중인 이메일입니다';
					msgEl.style.color = 'red';
					isEmailCheck = true; // 중복이면 true
				}
				else {
					msgEl.textContent = '사용가능한 이메일입니다';
					msgEl.style.color = 'green';
					isEmailCheck = false;
				}
			})
			.catch(error => {
				console.error('Error: ', error);
				msgEl.textContent = '통신 중 오류가 발생했습니다.';
		    msgEl.style.color = 'red';
			});
		}
		// ID 중복 Check
		function idCheck() {
			const mid = document.getElementById('mid').value;	
			const msgEl = document.getElementById('idMsg');	
			
			// '중복확인' 버튼 누르기 전에는 무조건 초기화
			isIdCheck = false;
			
			// 아이디 입력 필드가 비어있는지 확인
			if(!mid) {
				msgEl.textContent = '아이디를 입력해주세요';
				msgEl.style.color = 'red';
				return;
			}
			// 서버로 Ajax 요청(인증번호 확인)
			fetch('${ctp}/personal/idCheck?mid=' + encodeURIComponent(mid), {
				method	: 'get',
				headers: {
					'Content-Type': 'application/json'
				},
			})
			.then(response => response.json())
			.then(result => {
				if(result.isDuplicate) {
					msgEl.textContent = '이미 사용 중인 아이디입니다';
					msgEl.style.color = 'red';
					isIdCheck = false;
				}
				else {
					msgEl.textContent = '사용가능한 아이디입니다';
					msgEl.style.color = 'green';
					isIdCheck = true;
				}
			})
			.catch(error => {
				console.error('Error: ', error);
				msgEl.textContent = '통신 중 오류가 발생했습니다.';
		    msgEl.style.color = 'red';
			});
		}
		
		function fCheck() {
			
			const emailChecks = document.getElementById("emailChecks").value;
			if(emailChecks !== "true") {
				alert('이메일 인증을 완료해주세요');
				return false;
			}
			if(!isIdCheck) {
				alert('아이디 중복확인 버튼을 눌러주세요');
				document.getElementById('mid').focus();
				return false;
			}
			if(!isNickNameCheck) {
				alert('닉네임 중복확인 버튼을 눌러주세요');
				document.getElementById('nickname').focus();
				return false;
			}
			if(isEmailCheck) {
				alert('이메일 중복확인 버튼을 눌러주세요');
				document.getElementById('email').focus();
				return false;
			}
			if(!isEmailVerified) {
				alert('인증절차를 완료해주세요');
				document.getElementById('email').focus();
				return false;
			}
			
			// 주소 합치기(주소를 4개로 나누워 입력 받고, 마지막에 fullAddress만 있어서 백엔트 체크 시 null이 넘어감)
			const postcode	= document.getElementById("postcode").value.trim();
			const addr1			= document.getElementById("address").value.trim();
			const addrExtra = document.getElementById("extraAddress").value.trim();
			const addrDetail = document.getElementById("detailAddress").value.trim();
			const fullInput	= document.getElementById("fullAddress");
			
			if(!postcode || !addr1) {
				alert('우편번호 찾기를 이용해 주소를 입력해주세요');
				document.getElementById('postcode').focus();
				return false;
			}
			
			// 최종 주소 합치기
			let fullAddress = "";
			if(postcode) 	fullAddress += "["+ postcode +"]"
			if(addr1)			fullAddress += addr1 + " ";
			if(addrExtra)	fullAddress += addrExtra + " ";
			if(addrDetail)fullAddress += "("+addrDetail+")"; 
			fullInput.value = fullAddress;
			// 기본 유효성 검사
			if(!fullAddress || fullAddress.length < 5) {
				return false;
			}
			return true;
		}
		
		// 비밀번호 유효성 검사
		document.addEventListener("DOMContentLoaded", function() {
			const pwEl 	= document.getElementById("password");
			const pw2El = document.getElementById("password2");
			const pwMsg = document.getElementById("pwMsg");
			const pwMsg2 = document.getElementById("pwMsg2");
			const emailEl = document.getElementById("email");
			
			emailEl.addEventListener("input", function() {
				isEmailCheck = null; 		 // 이메일 수정되면 반드시 다시 체크하게 만듦
				isEmailVerified = false; // 인증도 무효화 처리
				document.getElementById("verifyMsg").textContent = ""; // 메세지 초기화
			});
			// 비밀번호 1차 체크
			function passwordCheck() {
				const password = pwEl.value;
				const regexp = /^(?=.*[a-zA-Z])(?=.*\d|.*[^\w\s]).{8,16}$/;
				if(!regexp.test(password)) {
					pwMsg.textContent = '비밀번호는 8~16자, 영문/숫자/특수문자 중 2가지 이상을 포함해야합니다.';
					pwMsg.style.color = 'red';
					return false;
				}
				else {
					pwMsg.textContent = '사용가능한 비밀번호입니다.';
					pwMsg.style.color = 'green';
					pwMsg.style.display = "block";
				}
			}
			// 비밀번호 2차 체크
			function passwordMatch() {
				if(pw2El.value === "") return;
				if(pwEl.value === pw2El.value) {
					pwMsg2.textContent = '비밀번호가 일치합니다.';
					pwMsg2.style.color = 'green';
				}
				else {
					pwMsg2.textContent = '비밀번호가 일치하지 않습니다. 비밀번호를 다시 확인해 주세요.';
					pwMsg2.style.color = 'red';
				}
			}
			pwEl.addEventListener("keyup", passwordCheck);
			pw2El.addEventListener("keyup", passwordMatch);
		});
	</script>
</head>
<body>
	<jsp:include page="/WEB-INF/views/include/nav.jsp" />
	
	
	<div class="sign-up-htm">
		<label for="tab-1" class="tab">회원가입</label>
	  <form:form modelAttribute="vo" name="myform" action="${ctp}/personal/join" method="post" onsubmit="return fCheck()">
	  		<input type="hidden" id="emailChecks" value="false" />
			  <div class="group">
			    <label for="mid" class="label">User ID</label>
			    <div style="display: flex; gap: 8px; margin-bottom: 10px;">
			      <form:input path="mid" id="mid" class="input" required="true" style="flex:1;" />
			      <button type="button" class="button" onclick="idCheck()" style="flex:0.2; font-size: 13px;">중복확인</button>
			    </div>
			    <div id="idMsg" class="form-msg">
			      <form:errors path="mid" cssClass="error-message"/>
			    </div>
			  </div>
			
			  <div class="group">
			    <label for="password" class="label">Password</label>
			    <form:password path="password" id="password" class="input" 
			    							 placeholder="비밀번호는 8~16자, 영문/숫자/특수문자 중 2가지 이상을 포함해야합니다" required="true" />
			    <div class="form-msg">
			    	<div id="pwMsg" class="form-msg">
				      <form:errors path="password" cssClass="error-message"/>
			    	</div>
			    </div>
			  </div>
			  <div class="group">
				  <label for="password2" class="label">Repeat Password</label>
				  <input type="password" name="passwordConfirm" id="password2" class="input" required />
				  <div id="pwMsg2" class="form-msg"></div>
				</div>
			
			  <div class="group">
			    <label for="email" class="label">Email Address</label>
			    <div style="display: flex; gap: 8px; margin-bottom: 10px;">
			      <form:input path="email" id="email" type="email" class="input" required="true" style="flex:1;" />
			      <button type="button" class="button" onclick="checkEmail()" style="flex:0.3; font-size: 12px;">이메일 확인</button>
			      <button type="button" class="button" onclick="sendCode()" style="flex:0.2; font-size: 12px;">인증번호</button>
			    </div>
			    <div id="verifyMsg" class="form-msg"></div>
			    <div id="eMsg" class="form-msg">
			      <form:errors path="email" cssClass="error-message"/>
			    </div>
			  </div>
			  <div class="group" id="verificationGroup" style="display: none;">
				  <label for="verificationCode" class="label"></label>
				  <div style="display: flex; gap: 8px; margin-bottom: 10px;">
				    <input id="verificationCode" type="text" class="input" style="flex:1;" placeholder="인증번호 입력">
				    <button type="button" class="button" onclick="emailCheck()" style="flex:0.5; font-size: 13px;">확인</button>
				  </div>
				</div>
			
			  <div class="group">
			    <label for="phoneNumber" class="label">Phone Number</label>
			    <form:input path="phoneNumber" id="phoneNumber" class="input" placeholder="010-1234-5678" required="true"/>
			    <div class="form-msg">
			      <form:errors path="phoneNumber" cssClass="error-message"/>
			    </div>
			  </div>
			
			  <div class="group">
			    <label for="name" class="label">Name</label>
			    <form:input path="name" id="name" class="input" required="true"/>
			    <div class="form-msg">
			      <form:errors path="name" cssClass="error-message"/>
			    </div>
			  </div>
			
			  <div class="group">
			    <label for="nickname" class="label">Nickname</label>
			    <div style="display: flex; gap: 8px; margin-bottom: 10px;">
			      <form:input path="nickname" id="nickname" class="input" required="true" style="flex:1;"/>
			      <button type="button" class="button" onclick="nickNameCheck()" style="flex:0.2; font-size: 13px;">중복확인</button>
			    </div>
			    <div id="nickMsg" class="form-msg">
			      <form:errors path="nickname" cssClass="error-message"/>
			    </div>
			  </div>
			
			  <div class="group">
			    <label for="birthDate" class="label">Birth Date</label>
			    <div style="display: flex; gap: 8px; margin-bottom: 10px;">
				    <form:input path="birthDate" id="birthDate" type="date" class="input" required="true"
				    						min="1900-01-01" max="2999-12-31" pattern="\d{4}-\d{2}-\d{2}" />
				    <button type="button" onclick="document.getElementById('birthDate').showPicker()"
				     				style="background: none; border: none; font-size: 30px">📅
				    </button>
			    </div>
			    <div class="form-msg">
			      <form:errors path="birthDate" cssClass="error-message"/>
			    </div>
			  </div>
			
			  <div class="group">
			    <label class="label">Gender</label>
			    <form:select path="gender" class="input">
			      <form:option value="M">남자</form:option>
			      <form:option value="F">여자</form:option>
			      <form:option value="O">기타</form:option>
			    </form:select>
			  </div>
			
			  <div class="group">
			    <label for="address" class="label">Address</label>
			    <div style="display: flex; gap: 8px; margin-bottom: 10px;">
			      <input type="text" name="postcode" id="postcode" class="input" placeholder="'우편번호 찾기'를 이용해주세요" style="flex:0 0 70%;" readonly>
			      <input type="button" onclick="execDaumPostcode()" class="button" value="우편번호 찾기" style="flex:1;">
			    	<div class="form-msg">
			      	<form:errors path="address" cssClass="error-message"/>
			    	</div>
			    </div>
			    <div id="addresshide" style="display:none; margin-top:10px;">
			      <input type="text" name="addr1" id="address" class="input" placeholder="주소" style="margin-top:10px;">
			      <input type="text" name="addrExtra" id="extraAddress" class="input" placeholder="상세주소" style="margin-top:10px; display:none;">
			      <input type="text" name="addrDetail" id="detailAddress" class="input" placeholder="참고항목" style="margin-top:10px;">
			    </div>
			    <input type="hidden" id="fullAddress" name="address">
			  </div>
			
			  <div class="group">
			    <button type="submit" class="button">Sign Up</button>
			  </div>
			</form:form>
	  <div class="hr"></div>
	</div>
</body>
</html>