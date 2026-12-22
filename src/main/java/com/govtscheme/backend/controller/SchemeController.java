package com.govtscheme.backend.controller;

import com.govtscheme.backend.entity.Scheme;
import com.govtscheme.backend.service.SchemeService;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;

// Receives HTTP requests and returns data
@RestController

// Base URL for scheme-related APIs
@RequestMapping("/api/schemes")

public class SchemeController {

    private final SchemeService schemeService;

    // Constructor dependency injection
    public SchemeController(SchemeService schemeService) {
        this.schemeService = schemeService;
    }

    // API to retrieve total number of schemes
    @GetMapping("/count")
    public long getTotalSchemes() {
        return schemeService.getTotalSchemes();
    }

    // API to retrieve a scheme using its ID
    @GetMapping("/{id}")
    public ResponseEntity<Scheme> getSchemeById(
            @PathVariable Integer id) {

        return schemeService.getSchemeById(id)
                .map(ResponseEntity::ok)
                .orElseGet(() ->
                    ResponseEntity.notFound().build());
    }
}