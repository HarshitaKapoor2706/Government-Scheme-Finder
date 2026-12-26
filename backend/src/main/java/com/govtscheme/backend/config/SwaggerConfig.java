package com.govtscheme.backend.config;

import org.springframework.context.annotation.Configuration;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.info.Info;
import io.swagger.v3.oas.annotations.security.SecurityScheme;
import io.swagger.v3.oas.annotations.enums.SecuritySchemeType;

@Configuration

// Define API documentation information
@OpenAPIDefinition(
    info = @Info(
        title = "Government Scheme Finder API",
        version = "1.0",
        description = "Government scheme search and personalized recommendations"
    )
)

// Configure JWT authentication in Swagger
@SecurityScheme(
    name = "bearerAuth",
    type = SecuritySchemeType.HTTP,
    scheme = "bearer",
    bearerFormat = "JWT"
)

public class SwaggerConfig {
}