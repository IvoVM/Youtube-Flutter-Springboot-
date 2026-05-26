package ivo.sqsconsumer;

import ivo.sqsconsumer.config.SqsProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
@EnableConfigurationProperties(SqsProperties.class)
public class SqsConsumerApplication {

    public static void main(String[] args) {
        SpringApplication.run(SqsConsumerApplication.class, args);
    }
}
