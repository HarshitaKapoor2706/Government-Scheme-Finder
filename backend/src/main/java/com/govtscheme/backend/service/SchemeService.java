package com.govtscheme.backend.service;

import com.govtscheme.backend.entity.Scheme;
import com.govtscheme.backend.repository.SchemeRepository;
import org.springframework.stereotype.Service;

import java.util.Optional;

// Tells Spring that this class handles business logic
@Service
public class SchemeService {

    // Repository used to access the database
    private final SchemeRepository schemeRepository;

    // Constructor injection
    public SchemeService(SchemeRepository schemeRepository) {
        this.schemeRepository = schemeRepository;
    }

    // Returns the total number of schemes
    public long getTotalSchemes() {
        return schemeRepository.count();
    }

    // Retrieves a particular scheme using its ID
    public Optional<Scheme> getSchemeById(Integer id) {
        return schemeRepository.findById(id);
    }
}