package com.govtscheme.backend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import java.util.List;

// Declares this class as a database entity
@Entity

// Maps this class to the MySQL schemes table
@Table(name = "schemes")

// Automatically generates getters and setters
@Getter
@Setter

// Automatically generates an empty constructor
@NoArgsConstructor

public class Scheme {

    // Primary key of the schemes table
    @Id
    @Column(name = "scheme_id")
    private Integer schemeId;

    // Name of the government scheme
    @Column(name = "scheme_name", nullable = false)
    private String schemeName;

    @Column(name = "short_title")
    private String shortTitle;

    // Converts MySQL JSON into a Java List
    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "category")
    private List<String> category;

    // Central or State level scheme
    @Column(name = "level")
    private String level;

    // List of applicable states
    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "state")
    private List<String> state;

    @Column(name = "nodal_ministry")
    private String nodalMinistry;

    // Detailed description of the scheme
    @Column(name = "details", columnDefinition = "LONGTEXT")
    private String details;

    @Column(name = "benefits", columnDefinition = "LONGTEXT")
    private String benefits;

    @Column(name = "eligibility_criteria", columnDefinition = "LONGTEXT")
    private String eligibilityCriteria;

    @Column(name = "application_process", columnDefinition = "LONGTEXT")
    private String applicationProcess;

    // Combined text for future semantic search
    @Column(name = "combined_text", columnDefinition = "LONGTEXT")
    private String combinedText;
}