package com.spring.springGroupS08.service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.springGroupS08.common.enums.RoleType;
import com.spring.springGroupS08.dao.UserDAO;
import com.spring.springGroupS08.vo.UserVO;

@Service
public class MemberServiceImpl implements MemberService {
	@Autowired UserDAO userDAO;
	@Autowired BCryptPasswordEncoder encoder;
	
	@Override
	public List<UserVO> getMemberList() {
		List<UserVO> members = userDAO.getMemberList();
//		for(int i = 0; i < members.size(); i++) {
//			UserVO vo = members.get(i); 					 // i번째 조직원 꺼내기
//			List<String> roleList = vo.getRoles(); // 권한 리스트 꺼내기
//			String roleName = RoleType.getTopRoleName(roleList); // 한글명 변환
//			vo.setProvider(roleName);
//		}
		// Mapper에서 쿼리 조인으로 해결하는게 좋음.(인원이 늘어나면 N+1 쿼리로 느려짐)
		for(UserVO vo : members) {
			List<String> roles = userDAO.getUserRoles(vo.getIdx());
			vo.setRoles(roles);
			String roleName = RoleType.getTopRoleName(roles);
			vo.setProvider(roleName); 
		}
		return members;
	}

	@Transactional
	@Override
	public void setAddMember(UserVO vo, String role) {
		// 비밀번호 암호화
		vo.setPassword(encoder.encode(vo.getPassword()));
		// 신규 조직원 생성 시 생년월일 입력란이 없기에 기본값 세팅
		if(vo.getBirthDate() == null) {
			vo.setBirthDate(LocalDate.of(2000, 1, 1));
		}
		// 가입일(입사일)/생성일 현재 시간으로 세팅
		vo.setRegDate(LocalDateTime.now());
		vo.setModDate(LocalDateTime.now());
		// DB 유저 등록
		userDAO.setAddMember(vo);
		// roleName으로 role 조회
		int roleId = userDAO.getMemberRoleId(role);
		// 테이블에 권한 매핑
		userDAO.setMemberRole(vo.getIdx(), roleId);
	}

	@Transactional
	@Override
	public void setUpdateMember(int idx, String mid, int status, String roles, LocalDate birthDate) {
    UserVO member = userDAO.getUserByIdx(idx);
    if(member == null) return;

    member.setMid(mid);
    member.setStatus(status);
    member.setBirthDate(birthDate);
    userDAO.setUpdateMember(member); 
    
    if(roles != null && !roles.isEmpty()) {
      int roleId = userDAO.getMemberRoleId(roles);
      userDAO.updateMemberRole(idx, roleId);
    }
	}
	
	
	
	
	
	
}
