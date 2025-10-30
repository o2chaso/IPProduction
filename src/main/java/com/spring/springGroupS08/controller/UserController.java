package com.spring.springGroupS08.controller;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import javax.mail.MessagingException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import javax.validation.Valid;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.spring.springGroupS08.service.EmailService;
import com.spring.springGroupS08.service.UserService;
import com.spring.springGroupS08.vo.UserVO;

@Controller
@RequestMapping("/personal")
public class UserController {
	@Autowired
	UserService userService;
	@Autowired
	BCryptPasswordEncoder passwordEncoder;
	@Autowired
	EmailService emailService;
	
	/* 회원가입 Get 요청 */
	@GetMapping("/join")
	public String joinGet(Model model) {
		model.addAttribute("vo", new UserVO());
		return "personal/join";
	}

	/* 회원가입 Post 요청 */
	@PostMapping("/join")
	public String joinPost(@Valid @ModelAttribute("vo") UserVO vo, BindingResult result, HttpSession session, Model model,
			RedirectAttributes redirect) {
		if (result.hasErrors()) {
			System.out.println("회원가입 유효성 검사 실패" + result);
			// 입력했던 값과 에러 메세지를 모델에 담아서 뷰로 전달
			model.addAttribute("vo", vo);
			return "personal/join";
		}
		// 모든 유효성 검사 통과 시
		try {
			// 회원가입이 성공하면 loginUser 객체에 새로 가입한 유저 정보가 담긴다.
			UserVO loginUser = userService.setUserJoin(vo);
			if (loginUser == null)
				return "redirect:/message/joinError";
			// sLoginUser라는 이름으로 세션에 유저 정보를 저장.
			session.setAttribute("sLoginUser", loginUser);
			// redirect 후에도 한 번만 유지되는 임시모델 사용
			redirect.addFlashAttribute("msg", loginUser.getName() + "님, 회원가입이 완료되었습니다 🎉🎉");
			// 새로고침 시 발생 할 오류를 고려해 forward 보단 redirect
			return "redirect:/personal/profile?idx=" + loginUser.getIdx();
		} catch (Exception e) {
			e.printStackTrace();
			return "redirect:/message/serverError";
		}
	}

	/* 이메일 인증(전송) */
	@ResponseBody
	@PostMapping("/sendCode")
	public String sendCodePost(@RequestParam("email") String email, HttpSession session) throws MessagingException {
		try {
			// Service가 예외를 던질 수 있으므로 try-catch로 감싸줌
			String code = emailService.sendCode(email, session);
			return code;
		} catch (Exception e) {
			// 이메일 발송 실패 시 예외를 잡아서 처리
			System.out.println(">>> 컨트롤러에서 이메일 발송 예외 처리: " + e.getMessage());
			e.printStackTrace();
			return "failure";
		}
	}

	/* 이메일 인증(확인) */
	@ResponseBody
	@PostMapping("/emailCheck")
	public String emailCheckPost(@RequestParam("code") String code, HttpSession session) {
		return emailService.checkCode(code, session);
	}

	/* 일반 로그인 */
	@GetMapping("/login")
	public String loginGet(HttpServletRequest request, HttpSession session) {
		String referer = request.getHeader("referer");
		// 로그인 페이지 자체가 아닌 경우에만 저장
		if(referer != null && !referer.contains("/login")) {
			session.setAttribute("prePage", referer);
		}
		return "personal/login";
	}

	@PostMapping("/login")
	public String loginPost(Model model, HttpSession session, @RequestParam("mid") String mid,
			@RequestParam("password") String password) {
		UserVO user = userService.getlogin(mid, password);
		if (user == null) return "redirect:/message/LoginError";
		if (user.getStatus() == 0) return "redirect:/message/LoginLock";
		session.setAttribute("sLoginUser", user);
		session.setAttribute("sMid", mid);
		session.setAttribute("sRoles", userService.getUserRoles(user.getIdx()));
		
		// Interceptor에서 저장한 redirectLogin 우선 처리
		String redirectLogin = (String) session.getAttribute("redirectLogin");
		if(redirectLogin != null) {
			session.removeAttribute("redirectLogin");
			return "redirect:" + redirectLogin;
		}
		
		// 이전 페이지 복귀 로직
		String prePage = (String) session.getAttribute("prePage");
		if(prePage != null) {
			session.removeAttribute("prePage");
			return "redirect:" + prePage;
		}
		return "redirect:/";
	}

	/* 로그아웃 */
	@GetMapping("/logout")
	public String logoutGet(HttpSession session, HttpServletRequest request) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		String accessToken = (String) session.getAttribute("KakaoAccessToken");
		
		if(loginUser != null && "kakao".equals(loginUser.getProvider()) && accessToken != null) {
			System.out.println("accessToken: " + accessToken);
			String url = "https://kapi.kakao.com/v1/user/unlink";
			HttpHeaders headers = new HttpHeaders();
			headers.set("Authorization", "Bearer " + accessToken);
			HttpEntity<String> entity = new HttpEntity<String>(headers);
			RestTemplate restTemplate = new RestTemplate();
			String response = restTemplate.postForObject(url, entity, String.class);
			System.out.println("카카오 로그아웃 응답: " + response);
		}
		request.getSession().invalidate();
		return "redirect:/";
	}
	
	/* 카카오 로그인 */
	@GetMapping("/kakaoLogin")
	public String kakaoLoginGet(@RequestParam("nickName") String nickName, @RequestParam("email") String email,
			@RequestParam("accessToken") String accessToken, HttpSession session, RedirectAttributes redirectAttributes) {
		UserVO kakaoUser = userService.kakaoLoginUser(nickName, email, accessToken);
		// 이전 페이지 복귀 로직
		String prePage = (String) session.getAttribute("prePage");
		
		// 1. 카카오 계정으로 이미 가입된 경우 → 로그인 처리
		if (kakaoUser != null) {
			session.setAttribute("KakaoAccessToken", accessToken);
			session.setAttribute("sLoginUser", kakaoUser);
			session.setAttribute("sRoles", userService.getUserRoles(kakaoUser.getIdx()));
			if(prePage != null) {
				session.removeAttribute("prePage");
				return "redirect:" + prePage;
			}
			
			return "redirect:/";
		}
		// 2. 이메일이 기존 유저에 의해 사용 중인지 확인(일반 가입자)
		UserVO useEmail = userService.getEmailCheck(email);
		if(useEmail != null) {
			redirectAttributes.addFlashAttribute("email", email);
			return "redirect:/message/emailChecks";
		}
		// 3. 위 두 조건이 아니면 신규 카카오 회원가입
		kakaoUser = userService.kakaoJoinUser(nickName, email);
		session.setAttribute("KakaoAccessToken", accessToken);
		session.setAttribute("sLoginUser", kakaoUser);
		session.setAttribute("sRoles", userService.getUserRoles(kakaoUser.getIdx()));
		if(prePage != null) {
			session.removeAttribute("prePage");
			return "redirect:" + prePage;
		}
		
		return "redirect:/";
	}

	  @GetMapping("/kakaoLogout") 
	  public String kakaoLogoutGet(HttpSession session,
	  HttpServletRequest request) { 
		  session.getAttribute("sAccessToken");
		  //System.out.println("logout(accessToken) : " + accessToken); String reqURL =
		  
		  return "redirect:/"; 
	  }
	 

	/* 프로필 조회 */
	@GetMapping("/profile")
	public String profileGet(Model model, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if (loginUser == null)
			return "redirect:/personal/login";
		model.addAttribute("vo", userService.getprofile(loginUser.getMid()));
		return "personal/profile";
	}

	/* 프로필 업데이트 */
	@GetMapping("/profileUpdate")
	public String profileUpdateGet(Model model, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if (loginUser == null)
			return "redirect:/personal/login";
		model.addAttribute("vo", userService.getprofile(loginUser.getMid()));
		return "personal/profileUpdate";
	}

	@PostMapping("/profileUpdate")
	public String profileUpdatePost(UserVO vo, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if (loginUser == null)
			return "redirect:/personal/login";
		// 본인 계정만 수정되도록 로그인 된 본인 idx 세팅
		vo.setIdx(loginUser.getIdx());
		// 나머지 로직(중복체크, DB update, 세션 갱신)은 전부 Service에서 처리(관심사 분리연습)
		return userService.updateProfile(vo, session);
	}

	/* 프로필 이미지 업로드 */
	@PostMapping("/profileImage")
	public String profileImagePost(@RequestParam("profileImage") MultipartFile file, HttpSession session)
			throws IllegalStateException, IOException {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if (loginUser == null)
			return "personal/login";
		boolean success = userService.updateProfileImage(file, loginUser, session);
		if (!success)
			return "redirect:/message/profileUpdateError";
		return "redirect:/personal/profile";
	}

	/* 탈퇴 안내 페이지 */
	@GetMapping("/userDelete")
	public String UserDeleteGet() {
		return "personal/userDelete";
	}

	/* 탈퇴 처리 */
	@ResponseBody
	@PostMapping("/userDelete")
	public String userDeletePost(@RequestParam("password") String password, HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("sLoginUser");
		if (loginUser == null)
			return "fail";
		boolean success = userService.requestUserDelete(loginUser.getIdx(), password, session);
		if (success) {
			session.invalidate();
			return "success";
		}
		return "fail";
	}

	/* 닉네임 중복 체크 */
	@ResponseBody // Map 객체를 JSON으로 변환해서 반환
	@GetMapping("/nickNameCheck")
	public Map<String, Boolean> nickNameCheckGet(@RequestParam String nickname) {
		boolean isDuplicate = userService.nickNameCheck(nickname);
		Map<String, Boolean> response = new HashMap<String, Boolean>();
		response.put("isDuplicate", isDuplicate);
		return response;
	}

	/* 이메일 중복 체크 */
	@ResponseBody // Map 객체를 JSON으로 변환해서 반환
	@GetMapping("/checkEmail")
	public Map<String, Boolean> emailCheckGet(@RequestParam String email) {
		boolean isDuplicate = userService.getCheckEmail(email);
		Map<String, Boolean> response = new HashMap<String, Boolean>();
		response.put("isDuplicate", isDuplicate);
		return response;
	}

	/* 아이디 중복 체크 */
	@ResponseBody // Map 객체를 JSON으로 변환해서 반환
	@GetMapping("/idCheck")
	public Map<String, Boolean> idCheckGet(@RequestParam String mid) {
		boolean isDuplicate = userService.getIdCheck(mid);
		Map<String, Boolean> response = new HashMap<String, Boolean>();
		response.put("isDuplicate", isDuplicate);
		return response;
	}
}
