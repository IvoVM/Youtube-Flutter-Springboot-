package ivo.backend.dto.auth;

import ivo.backend.dto.user.UserPublicDto;

public record LoginResponse(UserPublicDto user, String accessToken) {}
