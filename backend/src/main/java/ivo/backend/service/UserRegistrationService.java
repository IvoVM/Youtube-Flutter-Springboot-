package ivo.backend.service;

import ivo.backend.dto.RegisterRequest;
import ivo.backend.dto.RegisterResponse;
import ivo.backend.entity.User;
import ivo.backend.repository.UserRepository;
import ivo.backend.security.JwtTokenService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserRegistrationService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenService jwtTokenService;

    public UserRegistrationService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtTokenService jwtTokenService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenService = jwtTokenService;
    }

    @Transactional
    public RegisterResponse register(RegisterRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            throw new EmailAlreadyRegisteredException("Ya existe una cuenta con este email");
        }

        User user = new User();
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setDisplayName(
                request.displayName() != null && !request.displayName().isBlank()
                        ? request.displayName().trim()
                        : null);

        try {
            User saved = userRepository.save(user);
            String accessToken = jwtTokenService.createAccessToken(saved.getId());
            return new RegisterResponse(saved.getId(), saved.getEmail(), "Cuenta creada", accessToken);
        } catch (DataIntegrityViolationException ex) {
            throw new EmailAlreadyRegisteredException("Ya existe una cuenta con este email", ex);
        }
    }
}
