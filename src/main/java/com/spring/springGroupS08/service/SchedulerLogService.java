package com.spring.springGroupS08.service;

import java.util.List;

import com.spring.springGroupS08.vo.SchedulerLogVO;

public interface SchedulerLogService {

	List<SchedulerLogVO> getRecentLogs();
	void insertLog(SchedulerLogVO vo);
}
