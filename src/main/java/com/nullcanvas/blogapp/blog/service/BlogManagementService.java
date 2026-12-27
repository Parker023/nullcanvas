package com.nullcanvas.blogapp.blog.service;

import com.nullcanvas.blogapp.blog.repository.BlogRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

/**
 * @author Anirudh
 * @since 13/06/26
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class BlogManagementService {

	private final BlogRepository blogRepository;

	@Transactional
	public void deleteBlog(UUID blogId) {
		long deletedRows = blogRepository.deleteByPublicId(blogId);
		if (deletedRows == 0) {
			log.warn("Blog deletion found no matching record blogId={}", blogId);
			return;
		}
		log.info("Blog deleted blogId={} rows={}", blogId, deletedRows);
	}

	@Transactional
	public void updateBlog(UUID blogId) {
	}

	@Transactional
	public int cleanupAbandonedDrafts() {

		Instant cutoff = Instant.now().minus(1, ChronoUnit.DAYS);

		int deleted = blogRepository.deleteAbandonedDrafts(cutoff);
		if (deleted > 0) {
			log.info("Abandoned draft cleanup completed deletedCount={}", deleted);
		}
		return deleted;
	}

}
