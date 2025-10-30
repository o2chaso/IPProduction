package com.spring.springGroupS08.service;

import java.util.List;
import java.util.Map;

import com.spring.springGroupS08.vo.VideoCacheVO;

public interface VideoService {

	int setChannelId(VideoCacheVO vo);

	void updateChannel(String channelId);

	List<VideoCacheVO> getVideos();

	Map<String, Object> getAdminDashoard();

	
}
