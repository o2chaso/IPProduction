package com.spring.springGroupS08.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import com.spring.springGroupS08.dao.VideoDAO;
import com.spring.springGroupS08.vo.SchedulerLogVO;
import com.spring.springGroupS08.vo.VideoCacheVO;

@Service
public class YoutubeScheduler {
	@Autowired VideoService videoService;
	@Autowired VideoDAO videoDAO;
	@Autowired SchedulerLogService logService;
	
	// @Scheduled(cron = "*/10 * * * * *")
	// cron = "초 분 시 일 월 요일" = 매일 새벽 3시 정각에 실행
	@Scheduled(cron = "0 0 3 * * *")
	public void channelScheduler() {
		List<VideoCacheVO> channelList = videoDAO.getAllChannelIds();
		for(VideoCacheVO ch : channelList) {
			try {
				videoService.updateChannel(ch.getChannelId());
			} catch (Exception e) {
				System.out.println("새벽 3시 이벤트 오류 발생!!!!!");
			}
		}
		System.out.println("새벽 3시 갱신 완료...!");
	}
	
	// 이벤트 캐치 후 업데이트
	@Scheduled(cron = "0 0 * * * *")
	public void eventWatcher() {
		List<VideoCacheVO> upcomingList = videoDAO.getUpcomingChannels();
		// 방송 예정 없음.
		if(upcomingList.isEmpty()) return;
		// 방송 예정 채널만 탐색, 이벤트 발생 upcoming → Live, 변화 없음 upcoming 유지
		for(VideoCacheVO ch : upcomingList) {
			try {
				videoService.updateChannel(ch.getChannelId());
				System.out.println("이벤트 감지! 동기화 성공!");
			} catch (Exception e) {
				System.out.println("이벤트 감지 오류: eventWatcher");
			}
		}
	}
	
	@Scheduled(cron = "0 0 * * * *")
	public void dailyLogUpdate() {
		int success = 0;
		int fail = 0;
		
		List<VideoCacheVO> channels = videoDAO.getAllChannelIds();
		for(VideoCacheVO ch : channels) {
			try {
				videoService.updateChannel(ch.getChannelId());
				success++;
			} catch (Exception e) {
				fail++;
			}
		}
		SchedulerLogVO log = new SchedulerLogVO();
		log.setJobName("dailyLogUpdate");
		log.setSuccessCount(success);
		log.setFailCount(fail);
		if(fail == 0) log.setMessage("전체 " + success + "개 채널 갱신 성공");
		else log.setMessage("일부 실패 발생: " + success + "개 채널 갱신 성공" + fail + "개 채널 실패");
		
		logService.insertLog(log);
	}
}
