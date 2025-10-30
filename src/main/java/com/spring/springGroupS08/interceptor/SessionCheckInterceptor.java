package com.spring.springGroupS08.interceptor;

import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.ModelAndView;

public class SessionCheckInterceptor implements HandlerInterceptor{

	@Override
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		HttpSession session = request.getSession(false);
		// 세션 또는 로그인 정보가 없으면 로그인 페이지로 리다이렉트
		if(session == null || session.getAttribute("sLoginUser") == null) {
			String requestURI = request.getRequestURI();
			String contextPath = request.getContextPath();
			
			// contextPath 제거
			if(requestURI.startsWith(contextPath)) {
				requestURI = requestURI.substring(contextPath.length());
			}
			// 로그인 후 원래 페이지로 돌아오기
			session = request.getSession(true);
			session.setAttribute("redirectLogin", requestURI);
			response.sendRedirect(request.getContextPath() + "/personal/login");
			return false;
		}
		
		// 로그인이 되어 있다면 권한 체크
		@SuppressWarnings("unchecked")
		List<String> roles = (List<String>) session.getAttribute("sRoles");
		System.out.println("sRoles: " + roles);
		if(roles == null || roles.isEmpty()) {
			response.sendRedirect(request.getContextPath() + "/");
			return false;
		}
		// 관리자 페이지 접근 허용
		boolean adminRole = 
				roles.contains("ROLE_ADMIN") ||
				roles.contains("ROLE_MANAGER") ||
				roles.contains("ROLE_SUB_MANAGER");
		
		if(!adminRole) {
			response.sendRedirect(request.getContextPath() + "/");
			return false;
		}
		return true;
	}

	@Override
	public void postHandle(HttpServletRequest request, HttpServletResponse response, Object handler,
			ModelAndView modelAndView) throws Exception {
	}

	@Override
	public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex)
			throws Exception {
	}

}
