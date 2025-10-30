package com.spring.springGroupS08.service;

import java.io.File;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.spring.springGroupS08.dao.UserDAO;
import com.spring.springGroupS08.vo.KakaoAddressVO;
import com.spring.springGroupS08.vo.UserVO;

@Service
public class UserServiceImpl implements UserService {
	@Autowired UserDAO userDAO;
  @Autowired BCryptPasswordEncoder encoder;
  @Autowired EmailService emailService;
  
  /* 단순 조회 */
  @Override
  public List<Map<String, Object>> gettestList() { return userDAO.gettestList(); }
  @Override
  public List<String> getUserRoles(int idx) { return userDAO.getUserRoles(idx); }
  @Override
  public UserVO getMidCheck(String mid) { return userDAO.getMidCheck(mid); }
  @Override
  public UserVO getNickNameCheck(String nickname) { return userDAO.getNickNameCheck(nickname); }
  @Override
  public UserVO getEmailCheck(String email) { return userDAO.getEmailCheck(email); }
  @Override
  public UserVO getprofile(String mid) { return userDAO.getprofile(mid); }
  @Override
  public UserVO getLoginUser(String mid) { return userDAO.getLoginUser(mid); }

  /* 회원가입 */
  @Transactional
  @Override
  public UserVO setUserJoin(UserVO vo) {
    // 비밀번호 암호화
    vo.setPassword(encoder.encode(vo.getPassword()));
    // 기본 상태값 (활성화)
    if (vo.getStatus() == null) vo.setStatus(1);
    int res = userDAO.setUserJoin(vo);
    // 회원가입 성공 시
    if (res > 0) {
    	// 회원가입 성공 시 ROLE_USER 권한 부여 (roleId=9)
    	// useGeneratedKeys, keyProperty로 idx를 조회하지 않고 바로 꺼내올 수 있음.
    	userDAO.insertUserRole(vo.getIdx(), 9);
    	// 새로 가입된 유저 정보를 다시 조회해서 등급 정보까지 모두 담아온다.
    	UserVO loginUser = userDAO.getUserByIdx(vo.getIdx());
    	// 등급 정보(sRoles)를 UserVO에 추가
    	List<String> roles = userDAO.getUserRoles(loginUser.getIdx());
    	loginUser.setRoles(roles);
    	return loginUser;
    }
    return null;
  }
  /* 로그인 */
  @Override
  public UserVO getlogin(String mid, String password) {
    UserVO user = userDAO.getLoginUser(mid);
    if (user == null) return null;               // 아이디 없음
    if (user.getStatus() == 0) return null;      // 비활성화 계정
    boolean loginOk = false;
    if ("admin".equals(mid)) {
      // admin은 DB에 암호화 안 한 비번(1234) 직접 비교
      if (password.equals(user.getPassword())) loginOk = true;
    } 
    else {
      // 일반 유저는 암호화된 비밀번호 매칭
      if (encoder.matches(password, user.getPassword())) loginOk = true;
    }
    if (loginOk) {
	    //  roles 세팅
	    List<String> roles = userDAO.getUserRoles(user.getIdx());
	    user.setRoles(roles);
	    return user;
    }
    return null;
  }

  /* 프로필 수정 */
  @Transactional // DB업데이트 후 세션 갱신, DB반영 실패 시 세션 갱신도 안해야 하므로 트랜잭션 처리
  @Override
  public String updateProfile(UserVO vo, HttpSession session) {
    // 닉네임 중복 체크 (본인 제외)
    UserVO nickCheck = userDAO.getNickNameCheck(vo.getNickname());
    if (nickCheck != null && nickCheck.getIdx() != vo.getIdx()) 
        return "redirect:/message/nicknameCheck";
    // 이메일 중복 체크 (본인 제외)
    UserVO emailCheck = userDAO.getEmailCheck(vo.getEmail());
    if (emailCheck != null && emailCheck.getIdx() != vo.getIdx()) return "redirect:/message/emailCheck";
    // DB 업데이트
    int res = userDAO.updateProfile(vo);
    if (res == 0) return "redirect:/message/profileUpdateError";
    // 세션 갱신
    UserVO user = userDAO.getUserByIdx(vo.getIdx());
    List<String> roles = userDAO.getUserRoles(user.getIdx());
    user.setRoles(roles);
    session.setAttribute("sLoginUser", user);
  	return "redirect:/message/profileUpdateOk";

  }
  /* 프로필 이미지 업로드 */
  @Transactional // DB업데이트 + 파일 업로드 2단계 작업이라 트랜잭션 처리
  @Override
  public boolean updateProfileImage(MultipartFile file, UserVO loginUser, HttpSession session) {
    try {
      String realPath = session.getServletContext().getRealPath("/resources/img/profile");
      File dir = new File(realPath);
      if(!dir.exists()) dir.mkdirs();
      String oFileName = file.getOriginalFilename();
      String sFileName = oFileName.substring(oFileName.lastIndexOf(".")); // 확장자
      String nFileName = loginUser.getMid() + sFileName;
      File dest = new File(realPath, nFileName);
      file.transferTo(dest);
      loginUser.setProfileImage("/resources/img/profile/" + nFileName);
      int res = userDAO.updateProfileImage(loginUser);
      if (res == 0) return false;
      session.setAttribute("sLoginUser", loginUser);
      return true;
    } catch (IOException e) {
      e.printStackTrace();
      return false;
    }
  }
  /* 회원 탈퇴 (status=0, delete_request_date 세팅) */
  @Override
  public boolean requestUserDelete(int idx, String password, HttpSession session) {
		UserVO userData = userDAO.getUserByIdx(idx);
		if (userData != null && encoder.matches(password, userData.getPassword())) {
	    userDAO.requestUserDelete(idx);
	    return true;
		}
		return false;
  }
  /* 닉네임 중복확인 */
	@Override
	public boolean nickNameCheck(String nickname) {
		UserVO userNickName = userDAO.getNickNameCheck(nickname);
		return userNickName != null;
	}
	/* 이메일 중복확인 */
	@Override
	public boolean getCheckEmail(String email) {
		UserVO userEmail = userDAO.getEmailCheck(email);
		return userEmail != null;
	}
	/* 아이디 중복확인 */
	@Override
	public boolean getIdCheck(String mid) {
		UserVO userMid = userDAO.getMidCheck(mid);
		return userMid != null;
	}
	/* 카카오 지도 연습 */
	@Override
	public KakaoAddressVO getKakaoAddressSearch(String address) {
		return userDAO.getKakaoAddressSearch(address);
	}
	@Override
	public int setKakaoAddressInput(KakaoAddressVO vo) {
		return userDAO.setKakaoAddressInput(vo);
	}
	@Override
	public List<KakaoAddressVO> getKakaoAddressList() {
		return userDAO.getKakaoAddressList();
	}
	@Override
	public int setKakaoAddressDelete(String address) {
		return userDAO.setKakaoAddressDelete(address);
	}
	
	/* 카카오 로그인 */
	@Override
	public UserVO kakaoLoginUser(String nickName, String email, String accessToken) {
		// 카카오 로그인은 email + provider로 조회
		UserVO kakaoLogin = userDAO.kakaoLoginUser(email);
		if(kakaoLogin != null) {
			List<String> roles = userDAO.getUserRoles(kakaoLogin.getIdx());
			kakaoLogin.setRoles(roles);
			// 로그인 성공 시 권한 값 가진 정보를 리턴
			return kakaoLogin;
		}
		// 실패
		return null;
	}
	
	/* 카카오 회원가입 */
	@Override
	public UserVO kakaoJoinUser(String nickName, String email) {
		// 1. 카카오 계정 정보로 UserVO 생성
		//    - 필드에 null이 들어가면 DB 테이블, 유효성검사 등에서 오류 발생 할수 있음.
		UserVO vo = new UserVO();
		vo.setNickname(nickName);
		vo.setEmail(email);
		vo.setProvider("kakao");
		vo.setStatus(1);
		vo.setMid("kakao_" + email);
		vo.setName(nickName);
		vo.setPassword(encoder.encode("kakao_" + email));
		vo.setRegDate(LocalDateTime.now());
		vo.setModDate(LocalDateTime.now());
		
		// 2. 기존 로그인 로직과 동일(권한부여 및 자동로그인)
	  int res = userDAO.setkakaoUserJoin(vo);
    if (res > 0) {
    	userDAO.insertUserRole(vo.getIdx(), 9);
    	UserVO loginUser = userDAO.getUserByIdx(vo.getIdx());
    	List<String> roles = userDAO.getUserRoles(loginUser.getIdx());
    	loginUser.setRoles(roles);
    	return loginUser;
    }
    //3. 실패 시 null 리턴
    return null;
	}
}
