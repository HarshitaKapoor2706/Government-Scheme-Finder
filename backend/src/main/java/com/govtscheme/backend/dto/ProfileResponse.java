package com.govtscheme.backend.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
public class ProfileResponse {

    private Integer userId;
    private String name;
    private String email;
    private Integer age;
    private String gender;
    private String state;
    private BigDecimal annualIncome;
    private BigDecimal familyIncome;
    private String occupation;
    private String socialCategory;
}