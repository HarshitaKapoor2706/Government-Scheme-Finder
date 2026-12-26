package com.govtscheme.backend.service;

import com.govtscheme.backend.dto.RegisterRequest;
import com.govtscheme.backend.entity.User;
import com.govtscheme.backend.repository.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import com.govtscheme.backend.dto.LoginRequest;
import com.govtscheme.backend.security.JwtService;


@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    // Constructor dependency injection
  // Constructor dependency injection
public AuthService(
    UserRepository userRepository,
    PasswordEncoder passwordEncoder,
    JwtService jwtService
) {
    this.userRepository = userRepository;
    this.passwordEncoder = passwordEncoder;
    this.jwtService = jwtService;
}

    // Registration business logic
    public String register(RegisterRequest request) {

        // Convert email to lowercase and remove extra spaces
        String email = request.getEmail()
                              .trim()
                              .toLowerCase(Locale.ROOT);

        // Check whether email already exists
        if (userRepository.existsByEmail(email)) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Email already registered"
            );
        }

        // Check BCrypt password limit
        if (request.getPassword()
                   .getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Password exceeds 72 bytes"
            );
        }

        // Create a new User entity
        User user = new User();

        // Transfer data from DTO to Entity
        user.setName(request.getName().trim());
        user.setEmail(email);

        // Hash password using BCrypt
        user.setPasswordHash(
            passwordEncoder.encode(request.getPassword())
        );

        // Save user in MySQL
        userRepository.save(user);

        // Return success message to Controller
        return "User registered successfully";
    }
    public String login(LoginRequest request) {

    // Normalize the entered email
    String email = request.getEmail()
                          .trim()
                          .toLowerCase(Locale.ROOT);

    // Check BCrypt password byte limit
    if (request.getPassword()
               .getBytes(StandardCharsets.UTF_8).length > 72) {
        throw new ResponseStatusException(
            HttpStatus.UNAUTHORIZED,
            "Invalid email or password"
        );
    }

    // Find user in database using email
    User user = userRepository.findByEmail(email)
        .orElseThrow(() -> new ResponseStatusException(
            HttpStatus.UNAUTHORIZED,
            "Invalid email or password"
        ));

    // Compare entered password with stored password hash
    if (!passwordEncoder.matches(
            request.getPassword(),
            user.getPasswordHash()
        )) {
        throw new ResponseStatusException(
            HttpStatus.UNAUTHORIZED,
            "Invalid email or password"
        );
    }

  // Generate JWT after successful password verification
return jwtService.generateToken(email);
}
}