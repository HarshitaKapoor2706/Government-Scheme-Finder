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
public class RegisterRequest {

    // Name cannot be empty
    @NotBlank(message = "Name is required")
    @Size(max = 100)
    private String name;

    // Validate email format
    @NotBlank(message = "Email is required")
    @Email(message = "Invalid email address")
    @Size(max = 255)
    private String email;

    // Validate password length
    @NotBlank(message = "Password is required")
    @Size(min = 8, max = 72,
          message = "Password must be 8 to 72 characters")
    private String password;
}