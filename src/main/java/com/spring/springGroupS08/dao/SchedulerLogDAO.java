package com.spring.springGroupS08.dao;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.SchedulerLogVO;

@Mapper
public interface SchedulerLogDAO {
	List<SchedulerLogVO> getRecentLogs();

	void insertLog(@Param("vo") SchedulerLogVO vo);
}
