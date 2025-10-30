package com.spring.springGroupS08.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.spring.springGroupS08.service.VideoService;
import com.spring.springGroupS08.vo.VideoCacheVO;

@Controller
@RequestMapping("/streaming")
public class YoutubeController {
	@Autowired VideoService videoService;
	
	@GetMapping("/streaming")
	public String streamingGet(Model model) {
		
		List<VideoCacheVO> videoList = videoService.getVideos();
		model.addAttribute("videoList", videoList);
		return "streaming/streaming";
	}
	
	@GetMapping("/watch")
	public String watchGet(@RequestParam("videoId") String videoId, Model model) {
		List<VideoCacheVO> videoList = videoService.getVideos();
		model.addAttribute("videoList", videoList);
		model.addAttribute("videoId", videoId);
		return "streaming/watch";
	}
}
