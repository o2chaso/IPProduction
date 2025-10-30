package com.spring.springGroupS08.controller;

import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.spring.springGroupS08.dao.UserDAO;
import com.spring.springGroupS08.service.MemberService;
import com.spring.springGroupS08.service.UserService;
import com.spring.springGroupS08.vo.UserVO;




@Controller
@RequestMapping("/personal/admin/memberService")
public class AdminMemberController {
	@Autowired UserService userService;
	@Autowired MemberService memberService;
	@Autowired UserDAO userDAO;
	
	@GetMapping("/memberSearch")
	public String adminMenuGet(Model model) {
		model.addAttribute("members", memberService.getMemberList());
		return "personal/admin/memberService/memberSearch";
	}
	
	@GetMapping("/addMember")
	public String addMemberGet() {
		return "personal/admin/memberService/addMember";
	}
	@PostMapping("/addMemberOk")
	public String addMemberOkPost(@ModelAttribute UserVO vo,
																@RequestParam("role") String role, Model model) {
		memberService.setAddMember(vo, role);
		model.addAttribute("msg", "등록 완료");
		return "personal/admin/memberService/addMember";
	}
	@GetMapping("/updateMember")
	public String updateMemberGet(@RequestParam("idx") int idx, Model model) {
		UserVO member = userDAO.getUserByIdx(idx);
		List<String> roles = userDAO.getUserRoles(idx);
    member.setRoles(roles);
    model.addAttribute("member", member);
		model.addAttribute("member", member);
		return "personal/admin/memberService/updateMember";
	}
	
	@PostMapping("/updateMember")
	public String updateMemberPost(
			@RequestParam("idx") int idx,
	    @RequestParam("mid") String mid,
	    @RequestParam("status") int status,
			@RequestParam("roles") String roles, 
			@RequestParam("birthDate")@DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate birthDate, 
			RedirectAttributes redirectAttributes) {

    if(memberService == null) {
		  redirectAttributes.addFlashAttribute("msg", "서버 오류: memberService 주입 실패");
		  return "redirect:/personal/admin/memberService/updateMember?idx=" + idx;
    }
    
		try {
			memberService.setUpdateMember(idx, mid, status, roles, birthDate);
			redirectAttributes.addFlashAttribute("msg", "수정 완료");
		} catch (Exception e) {
			System.out.println("❌ Service 실행 중 예외 발생: " + e.getMessage());
			redirectAttributes.addFlashAttribute("msg", "수정 실패");
		}
		return "redirect:/personal/admin/memberService/updateMember?idx=" + idx;
	}
	
}
