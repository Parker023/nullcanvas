package com.nullcanvas.blogapp.blog.service;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

/** HTTP client for the MiniS3 v2 object API. */
@Component
@ConditionalOnProperty(name = "app.storage.provider", havingValue = "minis3")
@RequiredArgsConstructor
public class MiniS3StorageClient {

	@Value("${app.minis3.endpoint}")
	private String endpoint;

	@Value("${app.minis3.api-key}")
	private String apiKey;

	@Value("${app.minis3.bucket-name}")
	private String bucketName;

	private RestClient client() {
		return RestClient.builder().baseUrl(endpoint).build();
	}

	public void put(String key, String contentType, byte[] content) {
		client().put()
			.uri(objectPath(key))
			.header(HttpHeaders.AUTHORIZATION, "Bearer " + apiKey)
			.contentType(
					contentType == null ? MediaType.APPLICATION_OCTET_STREAM : MediaType.parseMediaType(contentType))
			.body(content)
			.retrieve()
			.toBodilessEntity();
	}

	public StoredObject get(String key) {
		ResponseEntity<byte[]> response = client().get()
			.uri(objectPath(key))
			.header(HttpHeaders.AUTHORIZATION, "Bearer " + apiKey)
			.retrieve()
			.toEntity(byte[].class);
		return new StoredObject(response.getBody(), response.getHeaders().getContentType(),
				response.getHeaders().getETag());
	}

	public String bucketName() {
		return bucketName;
	}

	private String objectPath(String key) {
		return "/api/v2/buckets/" + bucketName + "/objects/" + key;
	}

	public record StoredObject(byte[] bytes, MediaType contentType, String etag) {
	}

}
