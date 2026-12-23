package com.govtscheme.backend.repository;

// Import our entity class
import com.govtscheme.backend.entity.Scheme;

// Import Spring Data JPA repository
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

// Inherit ready-made database operations
public interface SchemeRepository
        extends JpaRepository<Scheme, Integer>{
       // - Scheme — entity class jiski table par operations perform karne hain.
//- Integer — us entity ki primary key ka datatype.
//- extends — JpaRepository ke methods inherit karna. 
//before ->  List<Scheme> findBySchemeNameContainingIgnoreCase( String keyword );

// Search matching schemes with pagination
// after applying pagination :
    Page<Scheme> findBySchemeNameContainingIgnoreCase(
        String keyword, Pageable pageable );

          // Native SQL query for multiple filters
    @Query(
        value = """
            SELECT * FROM schemes
            WHERE
            (:keyword IS NULL OR
             LOWER(scheme_name) LIKE CONCAT('%', LOWER(:keyword), '%'))

            AND
            (:state IS NULL OR
             JSON_CONTAINS(state, JSON_QUOTE(:state))
             OR JSON_CONTAINS(state, JSON_QUOTE('All')))

            AND
            (:category IS NULL OR
             JSON_CONTAINS(category, JSON_QUOTE(:category)))

            AND
            (:level IS NULL OR level = :level)

            ORDER BY scheme_id ASC
            """,

        // Count total matching schemes for pagination
        countQuery = """
            SELECT COUNT(*) FROM schemes
            WHERE
            (:keyword IS NULL OR
             LOWER(scheme_name) LIKE CONCAT('%', LOWER(:keyword), '%'))

            AND
            (:state IS NULL OR
             JSON_CONTAINS(state, JSON_QUOTE(:state))
             OR JSON_CONTAINS(state, JSON_QUOTE('All')))

            AND
            (:category IS NULL OR
             JSON_CONTAINS(category, JSON_QUOTE(:category)))

            AND
            (:level IS NULL OR level = :level)
            """,

        // Tell JPA that we are writing native SQL
        nativeQuery = true
    )

    // Receive filter values from the Service layer
    Page<Scheme> filterSchemes(
        @Param("keyword") String keyword,
        @Param("state") String state,
        @Param("category") String category,
        @Param("level") String level,
        Pageable pageable
    );

}