package com.govtscheme.backend.controller;

import com.govtscheme.backend.dto.ProfileUpdateRequest;
import com.govtscheme.backend.dto.ProfileResponse;
import com.govtscheme.backend.service.UserService;

import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.http.ResponseEntity;

import jakarta.validation.Valid;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;

@RestController
@RequestMapping("/api/users")
@SecurityRequirement(name = "bearerAuth")
public class UserController {

    private final UserService userService;

    // Constructor injection
    public UserController(UserService userService) {
        this.userService = userService;
    }

    // GET API to retrieve profile
    @GetMapping("/profile")
    public ResponseEntity<ProfileResponse> getProfile(
            Authentication authentication) {

        // Get authenticated user's email
        String email = authentication.getName();

        return ResponseEntity.ok(
                userService.getProfile(email));
    }

    // PUT API to update profile
    @PutMapping("/profile")
    public ResponseEntity<ProfileResponse> updateProfile(
            Authentication authentication,
            @Valid @RequestBody ProfileUpdateRequest request) {

        // Get authenticated user's email
        String email = authentication.getName();

        return ResponseEntity.ok(
                userService.updateProfile(email, request));
    }
}