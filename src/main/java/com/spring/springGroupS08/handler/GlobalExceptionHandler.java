package com.spring.springGroupS08.handler;

import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.servlet.NoHandlerFoundException;

@ControllerAdvice
public class GlobalExceptionHandler {
	// 404 Not Found
	@ExceptionHandler(NoHandlerFoundException.class)
	public String handle404(NoHandlerFoundException e, Model model) {
		model.addAttribute("errorCode", 404);
		return "errorPage/customError";
	}
	
	// 500, NullPointer 등 모든 예외
	@ExceptionHandler(Exception.class)
	public String handleException(Exception e, Model model) {
		model.addAttribute("errorCode", 500);
		return "errorPage/customError";
	}
	
	
}
