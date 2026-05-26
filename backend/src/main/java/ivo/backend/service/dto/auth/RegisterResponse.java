package ivo.backend.dto.auth;

public record RegisterResponse(Long id, String email, String message, String accessToken) {}
