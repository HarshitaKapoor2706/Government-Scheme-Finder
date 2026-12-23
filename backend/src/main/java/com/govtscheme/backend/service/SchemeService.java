package com.govtscheme.backend.service;

import com.govtscheme.backend.entity.Scheme;
import com.govtscheme.backend.repository.SchemeRepository;
import org.springframework.stereotype.Service;

import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;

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
    // Ab Service decide karegi ki kaunsa page aur kitne records retrieve karne hain.
// Search schemes with pagination
public Page<Scheme> searchSchemes(String keyword, int page, int size) {

    // Remove unnecessary spaces from the keyword
    keyword = keyword.trim();

    // Specify page number, page size and sorting order
    Pageable pageable = PageRequest.of(
        page, size, Sort.by("schemeId").ascending()
    );

    // Call repository to retrieve the requested page
    return schemeRepository.findBySchemeNameContainingIgnoreCase(
        keyword, pageable
    );
}


    // Retrieves a particular scheme using its ID
    public Optional<Scheme> getSchemeById(Integer id) {
        return schemeRepository.findById(id);
    }

    // Filter schemes with pagination
public Page<Scheme> filterSchemes(
    String keyword,
    String state,
    String category,
    String level,
    int page,
    int size
) {

    // Clean all filter values
    keyword = normalizeFilter(keyword);
    state = normalizeFilter(state);
    category = normalizeFilter(category);
    level = normalizeFilter(level);

    // Create pagination instructions
    Pageable pageable = PageRequest.of(page, size);

    // Pass all filters to the repository
    return schemeRepository.filterSchemes(
        keyword, state, category, level, pageable
    );
}
// Convert empty or unselected filters into null
private String normalizeFilter(String value) {

    // Check if the filter is missing or empty
    if (value == null || value.isBlank()) {
        return null;
    }

    // Check if the user selected All
    if (value.trim().equalsIgnoreCase("All")) {
        return null;
    }

    // Remove unnecessary spaces
    return value.trim();
}
}