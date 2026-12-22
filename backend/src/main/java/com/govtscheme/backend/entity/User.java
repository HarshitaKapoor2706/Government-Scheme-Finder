package com.govtscheme.backend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

// Maps this class to the users table
@Entity
@Table(name = "users")

@Getter
@Setter
@NoArgsConstructor

public class User {

    // Primary key with auto-increment
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "user_id")
    private Integer userId;

    @Column(name = "name", nullable = false)
    private String name;

    // Every user must have a unique email
    @Column(name = "email", unique = true, nullable = false)
    private String email;

    // Stores hashed password, not original password
    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Column(name = "age")
    private Integer age;

    @Column(name = "gender")
    private String gender;

    @Column(name = "state")
    private String state;

    @Column(name = "annual_income", precision = 12, scale = 2)
    private BigDecimal annualIncome;

    @Column(name = "family_income", precision = 12, scale = 2)
    private BigDecimal familyIncome;

    @Column(name = "occupation")
    private String occupation;

    @Column(name = "social_category")
    private String socialCategory;

    // MySQL automatically generates the timestamp
    @Column(name = "created_at",
            insertable = false, updatable = false)
    private LocalDateTime createdAt;
}