package com.spring.springGroupS08.vo;

import java.sql.Timestamp;

import lombok.Data;

@Data
public class SchedulerLogVO {
	private int id;
	private String jobName;
	private Timestamp executedAt;
	private int successCount;
	private int failCount;
	private String message;
	
}
