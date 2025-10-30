package com.spring.springGroupS08.vo;

import java.sql.Timestamp;

import lombok.Data;

@Data
public class VideoCacheVO {
	private int id;
	private String channelId;
	private String videoId;
	private String videoType;
	private String title;
	private String channelTitle;
	private String addChannelTitle;
	private String groupType;
	private Timestamp updatedAt;
	private Timestamp startTime;
	private Timestamp publishedAt;
	
}
