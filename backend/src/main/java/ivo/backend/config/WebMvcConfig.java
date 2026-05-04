package ivo.backend.config;

import ivo.backend.security.LoggedUserIdArgumentResolver;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    private final LoggedUserIdArgumentResolver loggedUserIdArgumentResolver;

    public WebMvcConfig(LoggedUserIdArgumentResolver loggedUserIdArgumentResolver) {
        this.loggedUserIdArgumentResolver = loggedUserIdArgumentResolver;
    }

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(loggedUserIdArgumentResolver);
    }
}
