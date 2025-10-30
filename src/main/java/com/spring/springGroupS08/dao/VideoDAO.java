package com.spring.springGroupS08.dao;

import java.util.List;
import java.util.Map;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.VideoCacheVO;

@Mapper
public interface VideoDAO {
	
	// 관리자 등록용 채널 insert
	int setChannelId(@Param("vo") VideoCacheVO vo);
	// 등록된 채널 리스트 조회
	List<VideoCacheVO> getAllChannelIds();
	// 그룹(분류)타입 조회
	String getGroupType(@Param("channelId") String channelId);
	String getAddChannelTitle(@Param("channelId") String channelId);
	void setVideo(@Param("vo") VideoCacheVO vo);
	List<VideoCacheVO> getVideos();
	// 이벤트 스케쥴러
	List<VideoCacheVO> getUpcomingChannels();
	int getStreamingCnt();
	int getVideoCnt();
	int getLiveStreamingCnt();
	List<Map<String, Object>> getGroupCont();
	
}
