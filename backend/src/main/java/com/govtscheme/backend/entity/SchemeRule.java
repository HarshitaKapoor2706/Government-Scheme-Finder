package com.govtscheme.backend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.List;
import java.math.BigDecimal;
import java.time.LocalDate;

// Maps this class to the scheme_rules table
@Entity
@Table(name = "scheme_rules")

@Getter
@Setter
@NoArgsConstructor

public class SchemeRule {

    // Primary key
    @Id
    @Column(name = "scheme_id")
    private Integer schemeId;

    // Relationship with the schemes table
    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId
    @JoinColumn(name = "scheme_id")
    private Scheme scheme;

    @Column(name = "scheme_name")
    private String schemeName;

    // Converts JSON into a Java List
    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "states")
    private List<String> states;

    @Column(name = "min_age")
    private Integer minAge;

    @Column(name = "max_age")
    private Integer maxAge;

    @Column(name = "max_income", precision = 12, scale = 2)
    private BigDecimal maxIncome;

    @Column(name = "income_type")
    private String incomeType;

    @Column(name = "gender")
    private String gender;

    @Column(name = "occupation")
    private String occupation;

    @Column(name = "social_category")
    private String socialCategory;

    @Column(name = "additional_conditions", columnDefinition = "LONGTEXT")
    private String additionalConditions;

    @Column(name = "official_link", columnDefinition = "TEXT")
    private String officialLink;

    @Column(name = "verified")
    private Boolean verified;

    @Column(name = "original_eligibility", columnDefinition = "LONGTEXT")
    private String originalEligibility;

    @Column(name = "verified_on")
    private LocalDate verifiedOn;

    @Column(name = "verification_notes", columnDefinition = "TEXT")
    private String verificationNotes;
}