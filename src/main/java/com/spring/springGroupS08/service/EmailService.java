package com.spring.springGroupS08.service;

import java.util.UUID;

import javax.mail.MessagingException;
import javax.mail.internet.MimeMessage;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import com.spring.springGroupS08.dao.UserDAO;
import com.spring.springGroupS08.vo.UserVO;

@Service
public class EmailService {
	@Autowired JavaMailSender javaMailSender;
	@Autowired UserDAO userDAO;
	
	public String sendCode(String email, HttpSession session) throws MessagingException {
		UserVO userEmail = userDAO.getEmailCheck(email);
		// DB에 Email이 없다면 수행, 있을 경우 문자를 반환 => Ajax에서 사용자에게 메세지
		if(userEmail == null) {
			try {
	      // 1. UUID를 사용해 인증 코드 생성 ( '-' 제외, 앞 8자리만 사용)
	      String mailCode = UUID.randomUUID().toString().replace("-", "").substring(0, 8);
	      // 2. 세션에 인증번호 저장
	      session.setAttribute("verificationCode", mailCode);
	      session.setAttribute("verificationCodeTime", System.currentTimeMillis() + (3 * 60 * 1000)); // 3분 유효기간
	      // 3. 이메일 발송 로직
	      MimeMessage message = javaMailSender.createMimeMessage();
	      MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
	      String from = "vocalyui123@gmail.com";
	      String title = "회원가입 이메일 인증번호";
	      String content = "<h1>[이메일 인증]</h1>" +
	                       "<br>안녕하세요. 회원가입을 위한 인증번호가 발급되었습니다." +
	                       "<br>아래 코드를 입력해 주세요." +
	                       "<br><br><b>인증 코드: " + mailCode + "</b>";
	      System.out.println("발송된 인증코드 : " + mailCode);
	      helper.setFrom(from);
	      helper.setTo(email);
	      helper.setSubject(title);
	      helper.setText(content, true);
	      javaMailSender.send(message);
	      System.out.println(">>> 이메일 발송 성공: " + email);
	      return "success"; // 성공 시 'success' 반환
		  } catch (MailException e) {
		      System.out.println(">>> 이메일 발송 실패: " + e.getMessage());
		      e.printStackTrace();
		      return "failure"; // 실패 시 'failure' 반환
		  }
		}
		else return "duplicate";
	}

	public String checkCode(String code, HttpSession session) {
		String sessionCode = (String) session.getAttribute("verificationCode");
		Long times = (Long) session.getAttribute("verificationCodeTime");
		// 세션에 인증 코드가 없는 경우
		if(sessionCode == null || times == null) return "expired"; // 세션 만료 응답
		// 인증 유효시간 만료 여부 확인
		if(System.currentTimeMillis() > times) return "expired"; // 시간 만료 응답
		// 사용자가 입력한 코드와 세션 코드를 비교
		if(code.equals(sessionCode)) {
			// 인증 성공 시 세션 정보 삭제 (재사용 방지)
			session.removeAttribute("verificationCode");
			session.removeAttribute("verificationCodeTime");
			return "success";
		}
		else return "fail"; // 실패 응답
	}
}
