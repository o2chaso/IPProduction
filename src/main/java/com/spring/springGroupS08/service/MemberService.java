package com.spring.springGroupS08.service;

import java.time.LocalDate;
import java.util.List;

import com.spring.springGroupS08.vo.UserVO;

public interface MemberService {
	List<UserVO> getMemberList();

	void setAddMember(UserVO vo, String role);
	void setUpdateMember(int idx, String mid, int status, String roles, LocalDate birthDate);

}
