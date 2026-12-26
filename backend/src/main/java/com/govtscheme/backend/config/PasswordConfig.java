package com.govtscheme.backend.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

// Tells Spring that this is a configuration class
@Configuration
public class PasswordConfig {

    // Register PasswordEncoder object in Spring container
    @Bean
    public PasswordEncoder passwordEncoder() {

        // Create and return BCrypt encoder
        return new BCryptPasswordEncoder();
    }
}