package ivo.backend.dto;

public record LoginResponse(UserPublicDto user, String accessToken) {}
