package com.govtscheme.backend.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
public class RecommendationResponse {

    // Unique ID of government scheme
    private Integer schemeId;

    // Name of government scheme
    private String schemeName;

    // Preliminary eligibility status
    private String status;

    // Conditions satisfied by the user
    private List<String> matchedConditions;

    // Conditions not satisfied by the user
    private List<String> unmatchedConditions;

    // Conditions requiring more information
    private List<String> pendingConditions;

    // Additional eligibility requirements
    private String additionalConditions;

    // Official government website
    private String officialLink;

    // Whether scheme rules are officially verified
    private Boolean verified;
}