package com.govtscheme.backend.repository;

import com.govtscheme.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

// Performs database operations on users
public interface UserRepository
        extends JpaRepository<User, Integer> {

    // Finds a user using their email
    Optional<User> findByEmail(String email);

    // Checks whether an email already exists
    boolean existsByEmail(String email);

    // login krte time to user apna email se hi krega isliye findbyid use nahi kia
}