package com.govtscheme.backend.repository;

// Import our entity class
import com.govtscheme.backend.entity.Scheme;

// Import Spring Data JPA repository
import org.springframework.data.jpa.repository.JpaRepository;

// Inherit ready-made database operations
public interface SchemeRepository
        extends JpaRepository<Scheme, Integer>
       // - Scheme — entity class jiski table par operations perform karne hain.
//- Integer — us entity ki primary key ka datatype.
//- extends — JpaRepository ke methods inherit karna. 
{

}