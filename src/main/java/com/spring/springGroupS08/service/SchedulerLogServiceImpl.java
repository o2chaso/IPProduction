package com.spring.springGroupS08.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.spring.springGroupS08.dao.SchedulerLogDAO;
import com.spring.springGroupS08.vo.SchedulerLogVO;

@Service
public class SchedulerLogServiceImpl implements SchedulerLogService {
	@Autowired SchedulerLogDAO logDAO;
	
	@Override
	public List<SchedulerLogVO> getRecentLogs() {
		return logDAO.getRecentLogs();
	}

	@Override
	public void insertLog(SchedulerLogVO vo) {
		logDAO.insertLog(vo);
	}
	

}
