package com.nullcanvas.blogapp.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

/**
 * Logs request method, path, response status, and elapsed time without recording payloads
 * or credentials.
 */
@Component
@Slf4j
public class HttpRequestLoggingFilter extends OncePerRequestFilter {

	private static final String HEALTH_PATH = "/actuator/health";

	@Override
	protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
			throws ServletException, IOException {
		long startedAt = System.nanoTime();
		try {
			filterChain.doFilter(request, response);
		}
		finally {
			long elapsedMs = (System.nanoTime() - startedAt) / 1_000_000;
			String message = "HTTP {} {} completed status={} durationMs={}";
			if (response.getStatus() >= 500) {
				log.warn(message, request.getMethod(), request.getRequestURI(), response.getStatus(), elapsedMs);
			}
			else {
				log.info(message, request.getMethod(), request.getRequestURI(), response.getStatus(), elapsedMs);
			}
		}
	}

	@Override
	protected boolean shouldNotFilter(HttpServletRequest request) {
		return HEALTH_PATH.equals(request.getRequestURI());
	}

}
