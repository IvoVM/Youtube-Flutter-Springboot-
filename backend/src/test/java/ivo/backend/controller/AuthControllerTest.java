package ivo.backend.controller;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import tools.jackson.databind.ObjectMapper;
import ivo.backend.config.JwtConfig;
import ivo.backend.config.SecurityConfig;
import ivo.backend.dto.auth.LoginRequest;
import ivo.backend.dto.auth.LoginResponse;
import ivo.backend.dto.auth.RegisterRequest;
import ivo.backend.dto.auth.RegisterResponse;
import ivo.backend.dto.user.UserPublicDto;
import ivo.backend.security.JwtAuthenticationFilter;
import ivo.backend.service.AuthService;
import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(controllers = AuthController.class)
@Import({SecurityConfig.class, JwtAuthenticationFilter.class, JwtConfig.class})
class AuthControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockitoBean
    private AuthService authService;

    @Test
    void registerReturns201AndBody() throws Exception {
        when(authService.register(any(RegisterRequest.class)))
                .thenReturn(new RegisterResponse(1L, "a@b.com", "Cuenta creada", "jwt-mock"));

        RegisterRequest body = new RegisterRequest("a@b.com", "password123", null);

        mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(1))
                .andExpect(jsonPath("$.email").value("a@b.com"))
                .andExpect(jsonPath("$.message").value("Cuenta creada"))
                .andExpect(jsonPath("$.accessToken").value("jwt-mock"));
    }

    @Test
    void loginReturns200AndUser() throws Exception {
        UserPublicDto user = new UserPublicDto(1L, "a@b.com", "Ana", Instant.parse("2026-01-01T00:00:00Z"));
        when(authService.login(any(LoginRequest.class)))
                .thenReturn(new LoginResponse(user, "jwt-login"));

        LoginRequest body = new LoginRequest("a@b.com", "secret12");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(body)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.accessToken").value("jwt-login"))
                .andExpect(jsonPath("$.user.id").value(1))
                .andExpect(jsonPath("$.user.email").value("a@b.com"))
                .andExpect(jsonPath("$.user.name").value("Ana"))
                .andExpect(jsonPath("$.user.createdAt").value("2026-01-01T00:00:00Z"));
    }
}
