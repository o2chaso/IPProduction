package com.spring.springGroupS08.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.spring.springGroupS08.dao.YoutubeKeyDAO;
import com.spring.springGroupS08.vo.YoutubeKeyVO;

@Service
public class YoutubeKeyServiceImpl implements YoutubeKeyService {
	@Autowired YoutubeKeyDAO youtubeKeyDAO;
	
	@Override
  public void saveApiKey(String keyValue) {
  	YoutubeKeyVO existingKey = youtubeKeyDAO.getLatestKey();
    if (existingKey == null) youtubeKeyDAO.insertApiKey(keyValue);
    else youtubeKeyDAO.updateApiKey(keyValue);
	}
	
	@Override
	public String getApiKey() {
	    return youtubeKeyDAO.getApiKey();
	    
	}

}
