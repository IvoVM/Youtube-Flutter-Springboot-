package ivo.backend.service;

import ivo.backend.dto.auth.LoginRequest;
import ivo.backend.dto.auth.LoginResponse;
import ivo.backend.dto.auth.RegisterRequest;
import ivo.backend.dto.auth.RegisterResponse;
import ivo.backend.dto.user.UserPublicDto;
import ivo.backend.entity.User;
import ivo.backend.exception.BusinessException;
import ivo.backend.repository.UserRepository;
import ivo.backend.security.JwtTokenService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenService jwtTokenService;

    public AuthService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtTokenService jwtTokenService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenService = jwtTokenService;
    }

    @Transactional(readOnly = true)
    public LoginResponse login(LoginRequest request) {
        String email = request.email().trim().toLowerCase();
        User user = userRepository
                .findByEmailIgnoreCase(email)
                .orElseThrow(
                        () -> new BusinessException(HttpStatus.UNAUTHORIZED, "Email o contraseña incorrectos"));

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new BusinessException(HttpStatus.UNAUTHORIZED, "Email o contraseña incorrectos");
        }

        UserPublicDto userDto =
                new UserPublicDto(user.getId(), user.getEmail(), user.getName(), user.getCreatedAt());
        String accessToken = jwtTokenService.createAccessToken(user.getId());
        return new LoginResponse(userDto, accessToken);
    }

    @Transactional
    public RegisterResponse register(RegisterRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            throw new BusinessException(HttpStatus.CONFLICT, "Ya existe una cuenta con este email");
        }

        User user = new User();
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setName(
                request.name() != null && !request.name().isBlank()
                        ? request.name().trim()
                        : null);

        try {
            User saved = userRepository.save(user);
            String accessToken = jwtTokenService.createAccessToken(saved.getId());
            return new RegisterResponse(saved.getId(), saved.getEmail(), "Cuenta creada", accessToken);
        } catch (DataIntegrityViolationException ex) {
            throw new BusinessException(HttpStatus.CONFLICT, "Ya existe una cuenta con este email", ex);
        }
    }
}
