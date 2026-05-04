package ivo.backend.security;

import ivo.backend.exception.BusinessException;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class LoggedUser {

    private LoggedUser() {
    }
    
    public static long requireLoggedUserId() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || auth instanceof AnonymousAuthenticationToken) {
            throw new BusinessException(HttpStatus.UNAUTHORIZED, "Se requiere autenticación");
        }
        if (auth.getPrincipal() instanceof Long id) {
            return id;
        }
        throw new BusinessException(HttpStatus.UNAUTHORIZED, "Se requiere autenticación");
    }
}
