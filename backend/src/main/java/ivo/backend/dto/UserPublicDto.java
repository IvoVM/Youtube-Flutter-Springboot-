package ivo.backend.dto;

import java.time.Instant;

public record UserPublicDto(Long id, String email, String name, Instant createdAt) {}
