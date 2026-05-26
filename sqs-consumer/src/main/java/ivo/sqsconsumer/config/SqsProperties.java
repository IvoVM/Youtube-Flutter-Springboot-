package ivo.sqsconsumer.config;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "app.sqs")
public record SqsProperties(
        @NotBlank String queueUrl,
        @Min(0) @Max(20) int waitTimeSeconds,
        @Min(1) @Max(10) int maxMessages,
        @Min(0) @Max(43200) int visibilityTimeout,
        @Min(100) long pollIntervalMs) {}
