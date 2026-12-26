package com.govtscheme.backend.controller;

import com.govtscheme.backend.dto.RecommendationResponse;
import com.govtscheme.backend.service.EligibilityService;

import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.http.ResponseEntity;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;

import java.util.List;

@RestController
@RequestMapping("/api/recommendations")
@SecurityRequirement(name = "bearerAuth")
public class RecommendationController {

    private final EligibilityService eligibilityService;

    // Constructor injection
    public RecommendationController(
            EligibilityService eligibilityService) {

        this.eligibilityService = eligibilityService;
    }

    // Protected recommendation API
    @GetMapping
    public ResponseEntity<List<RecommendationResponse>>
            getRecommendations(Authentication authentication) {

        // Extract authenticated user's email
        String email = authentication.getName();

        // Generate personalized recommendations
        return ResponseEntity.ok(
                eligibilityService.getRecommendations(email));
    }
}