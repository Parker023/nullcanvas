package com.nullcanvas.blogapp.blog.service;

import com.nullcanvas.blogapp.blog.dto.RemoteUploadType;
import com.nullcanvas.blogapp.blog.repository.BlogRepository;
import com.nullcanvas.blogapp.blog.util.BlogAppUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.io.FilenameUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.UUID;

/** Stores uploaded blog images in MiniS3. */
@Service
@ConditionalOnProperty(name = "app.storage.provider", havingValue = "minis3")
@RequiredArgsConstructor
@Slf4j
public class MiniS3RemoteResourceManagementService implements RemoteResourceManagementService {

	@Value("${app.public-api-url}")
	private String publicApiUrl;

	private final MiniS3StorageClient storageClient;

	private final BlogAppUtil appUtil;

	private final BlogRepository blogRepository;

	@Override
	@Transactional
	public String upload(MultipartFile file, RemoteUploadType type, UUID blogId) {
		String key = objectKey(file, blogId, type);
		try {
			storageClient.put(key, file.getContentType(), file.getBytes());
		}
		catch (IOException | RuntimeException exception) {
			log.error("Object upload failed provider=MiniS3 blogId={} uploadType={} sizeBytes={}", blogId, type,
					file.getSize(), exception);
			throw new IllegalStateException("Unable to upload object to MiniS3", exception);
		}
		log.info("Object upload completed provider=MiniS3 blogId={} uploadType={} sizeBytes={}", blogId, type,
				file.getSize());

		String publicUrl = publicApiUrl + "/v1/resources/public/" + key;
		if (type == RemoteUploadType.COVER_IMAGE) {
			blogRepository.findByPublicId(blogId).ifPresent(blog -> blog.setCoverImageUrl(publicUrl));
		}
		return publicUrl;
	}

	private String objectKey(MultipartFile file, UUID blogId, RemoteUploadType type) {
		String extension = FilenameUtils.getExtension(file.getOriginalFilename());
		if (extension == null || !extension.matches("[A-Za-z0-9]{1,10}")) {
			extension = "bin";
		}
		String prefix = type == RemoteUploadType.COVER_IMAGE ? "cover_image" : "content_image";
		return "blogs/" + blogId + "/" + prefix + appUtil.generateRandomFileHash() + "." + extension;
	}

}
