package com.nullcanvas.blogapp.blog.controller;

import com.nullcanvas.blogapp.blog.service.MiniS3StorageClient;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;

/** Public image delivery through the blog API, keeping MiniS3 credentials server-side. */
@RestController
@RequestMapping("/v1/resources")
@ConditionalOnProperty(name = "app.storage.provider", havingValue = "minis3")
@RequiredArgsConstructor
public class MiniS3PublicResourceController {

	private final MiniS3StorageClient storageClient;

	@GetMapping("/public/{*key}")
	public ResponseEntity<byte[]> get(@PathVariable("key") String pathKey) {
		String key = pathKey.startsWith("/") ? pathKey.substring(1) : pathKey;
		if (!key.matches("[A-Za-z0-9._/-]{1,255}") || key.contains("//") || key.contains("..")) {
			return ResponseEntity.badRequest().build();
		}

		MiniS3StorageClient.StoredObject object = storageClient.get(key);
		MediaType contentType = object.contentType() == null ? MediaType.APPLICATION_OCTET_STREAM
				: object.contentType();
		ResponseEntity.BodyBuilder response = ResponseEntity.ok()
			.contentType(contentType)
			.cacheControl(CacheControl.maxAge(Duration.ofDays(365)).cachePublic().immutable());
		if (object.etag() != null) {
			response.header(HttpHeaders.ETAG, object.etag());
		}
		return response.body(object.bytes());
	}

}
