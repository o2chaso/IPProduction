package com.spring.springGroupS08.dao;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.spring.springGroupS08.vo.YoutubeKeyVO;

@Mapper
public interface YoutubeKeyDAO {
  String getApiKey();
  void insertApiKey(@Param("keyValue") String keyValue);
  void updateApiKey(@Param("keyValue") String keyValue);
	YoutubeKeyVO getLatestKey();
	int countKeys();

}
