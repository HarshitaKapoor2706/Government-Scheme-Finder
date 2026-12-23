package com.govtscheme.backend.controller;

import com.govtscheme.backend.entity.Scheme;
import com.govtscheme.backend.service.SchemeService;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import java.util.List;
import org.springframework.data.domain.Page;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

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
    // API endpoint for searching government schemes
// Search API with pagination
@GetMapping("/search")
public Page<Scheme> searchSchemes(
    @RequestParam("keyword") String keyword,
    @RequestParam(value = "page", defaultValue = "0") int page,
    @RequestParam(value = "size", defaultValue = "10") int size
) {

    // Validate the search keyword
    if (keyword.isBlank()) {
        throw new ResponseStatusException(
            HttpStatus.BAD_REQUEST, "Keyword cannot be empty"
        );
    }

    // Validate page number and page size
    if (page < 0 || size < 1 || size > 100) {
        throw new ResponseStatusException(
            HttpStatus.BAD_REQUEST, "Invalid page or size"
        );
    }

    // Pass search and pagination parameters to Service
    return schemeService.searchSchemes(keyword, page, size);
}


// API endpoint for filtering government schemes
@GetMapping("/filter")
public Page<Scheme> filterSchemes(

    // Receive optional filters from the URL
    @RequestParam(value = "keyword", required = false) String keyword,
    @RequestParam(value = "state", required = false) String state,
    @RequestParam(value = "category", required = false) String category,
    @RequestParam(value = "level", required = false) String level,

    // Receive pagination parameters
    @RequestParam(value = "page", defaultValue = "0") int page,
    @RequestParam(value = "size", defaultValue = "10") int size
) {

    // Validate pagination parameters
    if (page < 0 || size < 1 || size > 100) {
        throw new ResponseStatusException(
            HttpStatus.BAD_REQUEST, "Invalid page or size"
        );
    }

    // Pass all parameters to the Service layer
    return schemeService.filterSchemes(
        keyword, state, category, level, page, size
    );
}
}