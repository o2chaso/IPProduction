package com.spring.springGroupS08.vo;

import java.time.LocalDateTime;

import lombok.Data;

@Data
public class ProductImageVO {
	private long imageId;
	private long productId;
	private String originalName;
	private String storedName;
	private long size;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;
}
