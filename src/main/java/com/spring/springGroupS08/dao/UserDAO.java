package com.spring.springGroupS08.dao;

import java.util.List;
import java.util.Map;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.KakaoAddressVO;
import com.spring.springGroupS08.vo.UserVO;

@Mapper
public interface UserDAO {
	UserVO getlogin(@Param("mid") String mid, @Param("password") String password);
	UserVO getMidCheck(@Param("mid") String mid);
	UserVO getNickNameCheck(@Param("nickname") String nickname);
	UserVO getEmailCheck(@Param("email") String email);
	UserVO getprofile(@Param("mid") String mid);
	UserVO getLoginUser(@Param("mid") String mid);
	UserVO getprofileIdx(@Param("idx") int idx);
	UserVO getUserByIdx(@Param("idx") int idx);
	int updateProfile(@Param("vo") UserVO vo);
	int setUserJoin(@Param("vo") UserVO vo);
	int updateProfileImage(@Param("loginUser") UserVO loginUser);
	void requestUserDelete(@Param("idx") int idx);
	void insertUserRole(@Param("userId") int userId, @Param("roleId") int roleId);

	List<Map<String, Object>> gettestList();
	List<String> getUserRoles(@Param("userId") int userId);
	
	
	
	KakaoAddressVO getKakaoAddressSearch(@Param("address") String address);
	int setKakaoAddressInput(@Param("vo") KakaoAddressVO vo);
	List<KakaoAddressVO> getKakaoAddressList();
	int setKakaoAddressDelete(@Param("address") String address);
	UserVO kakaoLoginUser(@Param("email") String email);
	int setkakaoUserJoin(@Param("vo") UserVO vo);
	
	
	List<UserVO> getMemberList();
	void setAddMember(@Param("vo") UserVO vo);
	int getMemberRoleId(@Param("role") String role);
	void setMemberRole(@Param("idx") int idx, @Param("roleId") int roleId);
	
	void updateMemberRole(@Param("userId") int userId, @Param("roleId") int roleId);
	void setUpdateMember(@Param("member") UserVO member);
}
