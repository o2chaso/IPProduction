package com.spring.springGroupS08.service;

import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.web.multipart.MultipartFile;

import com.spring.springGroupS08.vo.KakaoAddressVO;
import com.spring.springGroupS08.vo.UserVO;

public interface UserService {
	

	UserVO setUserJoin(UserVO vo);
	UserVO getlogin(String mid, String password);
	UserVO getLoginUser(String mid);
	UserVO getMidCheck(String mid);
	UserVO getNickNameCheck(String nickname);
	UserVO getEmailCheck(String email);
	UserVO getprofile(String mid);												// 프로필 조회
	String updateProfile(UserVO vo, HttpSession session); // 프로필 수정
	boolean updateProfileImage(MultipartFile file, UserVO loginUser, HttpSession session);
	boolean requestUserDelete(int idx, String password, HttpSession session);
	boolean nickNameCheck(String nickname);
	boolean getCheckEmail(String email);
	boolean getIdCheck(String mid);
	List<Map<String, Object>> gettestList();
	List<String> getUserRoles(int idx);
	
	
	
	
	
	
	// 카카오 연습
	KakaoAddressVO getKakaoAddressSearch(String address);
	
	int setKakaoAddressInput(KakaoAddressVO vo);
	List<KakaoAddressVO> getKakaoAddressList();
	int setKakaoAddressDelete(String address);
	// 카카오 로그인 / 회원가입
	UserVO kakaoLoginUser(String nickName, String email, String accessToken);
	UserVO kakaoJoinUser(String nickName, String email);
}
