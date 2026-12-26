package com.govtscheme.backend.controller;

import com.govtscheme.backend.dto.RegisterRequest;
import com.govtscheme.backend.service.AuthService;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import com.govtscheme.backend.dto.LoginRequest;
import jakarta.validation.Valid;
import java.util.Map;

// This class handles authentication API requests
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    // Constructor dependency injection
    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    // API endpoint for user registration
    @PostMapping("/register")
    public ResponseEntity<Map<String, String>> register(
        @Valid @RequestBody RegisterRequest request
    ) {

        // Pass registration data to Service
        String message = authService.register(request);

        // Return success message with HTTP status 201
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(Map.of("message", message));
    }
    // API endpoint for user login
@PostMapping("/login")
public ResponseEntity<Map<String, String>> login(
    @Valid @RequestBody LoginRequest request
) {

    // Verify credentials and receive generated JWT
    String token = authService.login(request);

    // Return success message and JWT to frontend
    return ResponseEntity.ok(
        Map.of(
            "message", "Login successful",
            "token", token
        )
    );
}
}