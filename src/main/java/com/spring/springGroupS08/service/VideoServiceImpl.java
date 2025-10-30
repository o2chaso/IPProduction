package com.spring.springGroupS08.service;

import java.net.HttpURLConnection;
import java.net.URL;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Scanner;

import org.json.JSONArray;
import org.json.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import com.spring.springGroupS08.dao.VideoDAO;
import com.spring.springGroupS08.vo.VideoCacheVO;

@Service
public class VideoServiceImpl implements VideoService {
	@Autowired
	VideoDAO videoDAO;
	@Autowired
	YoutubeKeyService youtubeKeyService;

	@Override
	public int setChannelId(VideoCacheVO vo) {
		int res = videoDAO.setChannelId(vo);
		if(res == 0) {
			throw new DuplicateKeyException("이미 등록된 채널입니다.");
		}
		return res;
	}

	@Override
	public void updateChannel(String channelId) {
		// 채널 그룹(분류) 정보 가져오기
		String groupType = videoDAO.getGroupType(channelId);
		String addChannelTitle = videoDAO.getAddChannelTitle(channelId);
		
		if(groupType == null) return;

		// 실시간 / 예정 방송 가져오기
		VideoCacheVO Streaming = fetchStreaming(channelId);
		if(Streaming != null) {
			Streaming.setGroupType(groupType);
			Streaming.setAddChannelTitle(addChannelTitle);
			videoDAO.setVideo(Streaming);
		}

		// 최신 영상 3개 가져오기
		List<VideoCacheVO> latestVideo = fetchLatestVideo(channelId);
		for(VideoCacheVO latest : latestVideo) {
			latest.setGroupType(groupType);
			latest.setAddChannelTitle(addChannelTitle);
			videoDAO.setVideo(latest);
		}
	}

	// 최신 영상 3개 가져오기 메서드
	private List<VideoCacheVO> fetchLatestVideo(String channelId) {
		List<VideoCacheVO> result = new ArrayList<>();
		try {
			String apiKey = youtubeKeyService.getApiKey();
			String url = "https://www.googleapis.com/youtube/v3/search" 
								 + "?part=snippet" 
								 + "&channelId=" + channelId
								 + "&type=video" 
								 + "&order=date" 
								 + "&maxResults=3" 
								 + "&key=" + apiKey;

			URL requestUrl = new URL(url);
			HttpURLConnection conn = (HttpURLConnection) requestUrl.openConnection();
			conn.setRequestMethod("GET");
			conn.connect();

			Scanner sc = new Scanner(conn.getInputStream());
			StringBuilder jsonResponse = new StringBuilder();
			while(sc.hasNext()) {
				jsonResponse.append(sc.nextLine());
			}
			sc.close();

			JSONObject json = new JSONObject(jsonResponse.toString());
			JSONArray items = json.optJSONArray("items");
			if(items == null || items.length() == 0) return result;

			for(int i = 0; i < items.length(); i++) {
				JSONObject it = items.getJSONObject(i);
				JSONObject idObj = it.getJSONObject("id");
				String videoId = idObj.optString("videoId", null);
				if(videoId == null) continue;

				JSONObject snippet = it.getJSONObject("snippet");

				VideoCacheVO vo = new VideoCacheVO();
				vo.setChannelId(channelId);
				vo.setVideoId(videoId);
				vo.setTitle(snippet.optString("title", ""));
				vo.setChannelTitle(snippet.optString("channelTitle", ""));
				vo.setVideoType("LATEST");
				if(snippet.has("publishedAt")) {
					try {
						vo.setPublishedAt(Timestamp.from(Instant.parse(snippet.getString("publishedAt"))));
					} catch (Exception e) {
						// parsing 문제 있으면 publishedAt 무시
					}
				}
				vo.setUpdatedAt(new Timestamp(System.currentTimeMillis()));

				result.add(vo);
			}
		} catch (Exception e) {
			// 실패하면 빈 리스트 반환 (호출부에서 처리)
		}
		return result;
	}

	// 실시간 / 예정 방송 가져오기 메서드
	private VideoCacheVO fetchStreaming(String channelId) {
		try {
			String apiKey = youtubeKeyService.getApiKey();
			// Live 영상 시도
			String url = "https://www.googleapis.com/youtube/v3/search" 
								 + "?part=snippet" 
								 + "&channelId=" + channelId
								 + "&type=video" 
								 + "&eventType=live"
								 + "&key=" + apiKey;

			// API 요청
			URL requestUrl = new URL(url);
			HttpURLConnection conn = (HttpURLConnection) requestUrl.openConnection();
			conn.setRequestMethod("GET");
			conn.connect();

			Scanner sc = new Scanner(conn.getInputStream());
			StringBuilder jsonResponse = new StringBuilder();
			while(sc.hasNext()) {
				jsonResponse.append(sc.nextLine());
			}
			sc.close();

			// JSON 파싱
			JSONObject json = new JSONObject(jsonResponse.toString());
			JSONArray items = json.getJSONArray("items");

			// live 없으면 upcoming으로 재시도
			if(items == null || items.length() == 0) {
				url = "https://www.googleapis.com/youtube/v3/search" 
						+ "?part=snippet" 
						+ "&channelId=" + channelId
						+ "&type=video" 
						+ "&eventType=upcoming" 
						+ "&key=" + apiKey;

				requestUrl = new URL(url);
				conn = (HttpURLConnection) requestUrl.openConnection();
				conn.setRequestMethod("GET");
				conn.connect();

				sc = new Scanner(conn.getInputStream());
				jsonResponse = new StringBuilder();
				while(sc.hasNext()) {
					jsonResponse.append(sc.nextLine());
				}
				sc.close();

				json = new JSONObject(jsonResponse.toString());
				items = json.optJSONArray("items");
				if(items == null || items.length() == 0) return null;
			}

			// 첫번째 영상 가져오기
			JSONObject first = items.getJSONObject(0);
			String videoId = first.getJSONObject("id").getString("videoId");
			JSONObject snippet = first.getJSONObject("snippet");
			String eventType = snippet.getString("liveBroadcastContent");
			
			// 예정(UPCOMING)일 경우 실제 예정 시간 조회
			if("upcoming".equals(eventType)) {
				String videoDetailUrl = "https://www.googleapis.com/youtube/v3/videos"
											        + "?part=liveStreamingDetails"
											        + "&id=" + videoId
											        + "&key=" + apiKey;

		    URL detailRequest = new URL(videoDetailUrl);
		    HttpURLConnection detailConn = (HttpURLConnection) detailRequest.openConnection();
		    detailConn.setRequestMethod("GET");
		    detailConn.connect();

		    Scanner detailSc = new Scanner(detailConn.getInputStream());
		    StringBuilder detailJson = new StringBuilder();
		    while(detailSc.hasNext()) {
		    	detailJson.append(detailSc.nextLine());
		    }
		    detailSc.close();

		    JSONObject detailObj = new JSONObject(detailJson.toString());
		    JSONArray detailItems = detailObj.optJSONArray("items");
		    if(detailItems != null && detailItems.length() > 0) {
		    	JSONObject liveDetails = detailItems.getJSONObject(0).optJSONObject("liveStreamingDetails");
			    if(liveDetails != null && liveDetails.has("scheduledStartTime")) {
				    Instant scheduledStart = Instant.parse(liveDetails.getString("scheduledStartTime"));
				    // 예정시간이 현재보다 3일 이상 과거면 무시(3일 = 3 * 24 * 60 * 60 = 259200초)
				    if(scheduledStart.isBefore(Instant.now().minusSeconds(259200)))	return null;
			    }
			  }
			}

			VideoCacheVO video = new VideoCacheVO();
			video.setChannelId(channelId);
			video.setVideoId(videoId);
			video.setTitle(snippet.getString("title"));
			video.setChannelTitle(snippet.getString("channelTitle"));
			video.setVideoType(eventType.equals("live") ? "LIVE" : "UPCOMING");
			video.setPublishedAt(Timestamp.from(Instant.parse(snippet.getString("publishedAt"))));
			video.setUpdatedAt(new Timestamp(System.currentTimeMillis()));

			return video;

		} catch (Exception e) {
			return null;
		}
	}

	@Override
	public List<VideoCacheVO> getVideos() {
		return videoDAO.getVideos();
	}

	@Override
	public Map<String, Object> getAdminDashoard() {
		Map<String, Object> status = new HashMap<String, Object>();
		
		// 등록된 전채 채널 수
		int streamingCnt = videoDAO.getStreamingCnt();
		// 전채 영상 수 
		int videoCnt = videoDAO.getVideoCnt();
		// 현재 Live 
		int liveStreamingCnt = videoDAO.getLiveStreamingCnt();
		// 그룹별 카운트
		List<Map<String, Object>> groupCnt = videoDAO.getGroupCont();
		Map<String, Integer> groupMap = new LinkedHashMap<String, Integer>();
		
		for(Map<String, Object> row : groupCnt) {
			String group = (String) row.get("group_type");
			int cnt = ((Number) row.get("cnt")).intValue();
			groupMap.put(group, cnt);
		}
		
		status.put("streamingCnt", streamingCnt);
    status.put("videoCnt", videoCnt);
    status.put("liveStreamingCnt", liveStreamingCnt);
		status.put("groupCnt", groupMap);	
		return status;
	}


}
