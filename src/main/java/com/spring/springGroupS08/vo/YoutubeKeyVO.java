package com.spring.springGroupS08.vo;

import java.sql.Timestamp;

import lombok.Data;

@Data
public class YoutubeKeyVO {
	private int id;
	private String keyValue;
	private Timestamp createdAt;
}
