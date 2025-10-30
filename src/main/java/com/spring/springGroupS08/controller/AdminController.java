package com.spring.springGroupS08.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.spring.springGroupS08.service.SchedulerLogService;
import com.spring.springGroupS08.service.UserService;
import com.spring.springGroupS08.service.VideoService;
import com.spring.springGroupS08.service.YoutubeKeyService;
import com.spring.springGroupS08.vo.VideoCacheVO;

@Controller
@RequestMapping("/personal/admin")
public class AdminController {
	@Autowired UserService userService;
	@Autowired VideoService videoService;
	@Autowired YoutubeKeyService youtubeKeyService;
	@Autowired SchedulerLogService logService;
	
	@GetMapping("/adminMenu")
	public String adminMenuGet(Model model) {
		model.addAllAttributes(videoService.getAdminDashoard());
		model.addAttribute("logList", logService.getRecentLogs());
		return "personal/admin/adminMenu";
	}
	
	@GetMapping("adminStreaming/addStreaming")
	public String addStreamingGet(Model model) {
    model.addAttribute("apiKey", youtubeKeyService.getApiKey());
    List<VideoCacheVO> channelList = videoService.getVideos();
    
		model.addAttribute("channelList", channelList);
    return "personal/admin/adminStreaming/addStreaming";
	}
	
	/* API key 등록 */
	@PostMapping("adminStreaming/setKey")
	public String setAPIKey(@RequestParam("myAPIKey") String myAPIKey, RedirectAttributes redirectAttributes) {
		youtubeKeyService.saveApiKey(myAPIKey);
	  redirectAttributes.addFlashAttribute("msg", "API 키가 등록되었습니다!");
	  return "redirect:/personal/admin/adminStreaming/addStreaming";
	}
	
	/* 방송 등록(채널 ID) */
	@PostMapping("adminStreaming/addStreaming")
	public String addStreamingPost(VideoCacheVO vo, RedirectAttributes redirectAttributes) {
		try {
			// 채널 정보 등록
			videoService.setChannelId(vo);
			// API 호출 + 영상 자동 수집
			videoService.updateChannel(vo.getChannelId());
			
			redirectAttributes.addFlashAttribute("msg", "채널이 등록되었습니다!");
		} catch (DuplicateKeyException e) {
			redirectAttributes.addFlashAttribute("msg", "이미 등록된 채널입니다!");
		}	catch (Exception e) {
			redirectAttributes.addFlashAttribute("msg", "addStreamingPost: 오류 발생");
		}
		return "redirect:/personal/admin/adminStreaming/addStreaming";
	}
}
