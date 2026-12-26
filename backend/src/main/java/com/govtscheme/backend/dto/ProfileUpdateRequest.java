
package com.govtscheme.backend.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
public class ProfileUpdateRequest {

    // User's age
    @Min(0)
    @Max(120)
    private Integer age;

    // User's gender
    @Size(max = 20)
    private String gender;

    // State of residence
    @Size(max = 100)
    private String state;

    // Individual annual income
    @DecimalMin("0.0")
    @Digits(integer = 10, fraction = 2)
    private BigDecimal annualIncome;

    // Annual family income
    @DecimalMin("0.0")
    @Digits(integer = 10, fraction = 2)
    private BigDecimal familyIncome;

    // Student, Farmer, Entrepreneur etc.
    @Size(max = 100)
    private String occupation;

    // General, SC, ST, OBC etc.
    @Size(max = 50)
    private String socialCategory;
}