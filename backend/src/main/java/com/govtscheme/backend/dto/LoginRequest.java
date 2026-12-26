package com.govtscheme.backend.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Size;

@Getter
@Setter
@NoArgsConstructor
public class LoginRequest {

    // Receive and validate user's email
    @NotBlank(message = "Email is required")
    @Email(message = "Invalid email address")
    @Size(max = 255)
    private String email;

    // Receive user's password
    @NotBlank(message = "Password is required")
    @Size(max = 72)
    private String password;
}