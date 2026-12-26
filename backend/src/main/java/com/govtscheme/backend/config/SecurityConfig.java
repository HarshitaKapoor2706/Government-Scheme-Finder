package com.govtscheme.backend.config;

import com.govtscheme.backend.security.JwtAuthenticationFilter;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtFilter;

    // Constructor injection
    public SecurityConfig(JwtAuthenticationFilter jwtFilter) {
        this.jwtFilter = jwtFilter;
    }

    // Prevent separate servlet registration of JWT filter
    @Bean
    public FilterRegistrationBean<JwtAuthenticationFilter> jwtFilterRegistration() {
        FilterRegistrationBean<JwtAuthenticationFilter> registration =
                new FilterRegistrationBean<>(jwtFilter);
        registration.setEnabled(false);
        return registration;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http)
            throws Exception {

        http
            // Disable CSRF for bearer-token based APIs
            .csrf(csrf -> csrf.disable())

            // Do not maintain server-side login sessions
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS))
.authorizeHttpRequests(auth -> auth

    // Allow Swagger UI and API documentation
    .requestMatchers(
        "/swagger-ui/**",
        "/swagger-ui.html",
        "/v3/api-docs/**",
        "/v3/api-docs.yaml"
    ).permitAll()

    // Allow registration and login without JWT
    .requestMatchers(
        HttpMethod.POST,
        "/api/auth/register",
        "/api/auth/login"
    ).permitAll()

    // Allow public scheme search APIs
    .requestMatchers(
        HttpMethod.GET,
        "/api/schemes/**"
    ).permitAll()

    // All other APIs require authentication
    .anyRequest().authenticated()
)

            // Disable default login mechanisms
            .formLogin(form -> form.disable())
            .httpBasic(basic -> basic.disable())

            // Return 401 for unauthenticated protected requests
            .exceptionHandling(exception -> exception
                .authenticationEntryPoint((request, response, error) ->
                    response.sendError(401, "Unauthorized")))

            // Execute JWT filter before standard authentication filter
            .addFilterBefore(jwtFilter,
                UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }
}