package com.govtscheme.backend.service;

import com.govtscheme.backend.dto.RecommendationResponse;
import com.govtscheme.backend.entity.User;
import com.govtscheme.backend.entity.SchemeRule;
import com.govtscheme.backend.repository.UserRepository;
import com.govtscheme.backend.repository.SchemeRuleRepository;

import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.List;
import java.math.BigDecimal;

@Service
public class EligibilityService {

    private final UserRepository userRepository;
    private final SchemeRuleRepository schemeRuleRepository;

    // Constructor injection
    public EligibilityService(
            UserRepository userRepository,
            SchemeRuleRepository schemeRuleRepository) {

        this.userRepository = userRepository;
        this.schemeRuleRepository = schemeRuleRepository;
    }

    // Main recommendation method
    public List<RecommendationResponse> getRecommendations(String email) {

        // Retrieve authenticated user's profile
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "User not found"));

        // Retrieve all 20 scheme rules
        List<SchemeRule> rules = schemeRuleRepository.findAll();

        List<RecommendationResponse> recommendations = new ArrayList<>();

        // Evaluate every scheme individually
      for (SchemeRule rule : rules) {

    // Evaluate scheme against user profile
    RecommendationResponse response = evaluateScheme(user, rule);

    // Add only potentially matching schemes
    if ("POTENTIAL_MATCH".equals(response.getStatus())) {

        recommendations.add(response);
    }

}     return recommendations;
    }

    // Evaluate a single scheme
    private RecommendationResponse evaluateScheme(
            User user, SchemeRule rule) {

        List<String> matched = new ArrayList<>();
        List<String> unmatched = new ArrayList<>();
        List<String> pending = new ArrayList<>();

        // Check all structured eligibility conditions
        checkAge(user, rule, matched, unmatched, pending);

        checkState(user, rule, matched, unmatched, pending);

        checkIncome(user, rule, matched, unmatched, pending);

        checkTextCondition(
                user.getGender(), rule.getGender(),
                "Gender", matched, unmatched, pending);

        checkTextCondition(
                user.getOccupation(), rule.getOccupation(),
                "Occupation", matched, unmatched, pending);

        checkTextCondition(
                user.getSocialCategory(), rule.getSocialCategory(),
                "Social category", matched, unmatched, pending);

        // Determine preliminary status
        String status;

        if (!unmatched.isEmpty()) {
            status = "NOT_MATCHED";

        } else if (!pending.isEmpty() || matched.isEmpty()) {
            status = "NEEDS_MORE_INFORMATION";

        } else {
            status = "POTENTIAL_MATCH";
        }

        // Additional requirements require manual verification
        if (rule.getAdditionalConditions() != null
                && !rule.getAdditionalConditions().isBlank()) {

            pending.add("Review additional eligibility requirements");
        }

        // Rules have not been officially verified
        if (!Boolean.TRUE.equals(rule.getVerified())) {
            pending.add("Official eligibility verification required");
        }

        // Prepare response DTO
        RecommendationResponse response = new RecommendationResponse();

        response.setSchemeId(rule.getSchemeId());
        response.setSchemeName(rule.getSchemeName());
        response.setStatus(status);
        response.setMatchedConditions(matched);
        response.setUnmatchedConditions(unmatched);
        response.setPendingConditions(pending);
        response.setAdditionalConditions(rule.getAdditionalConditions());
        response.setOfficialLink(rule.getOfficialLink());
        response.setVerified(rule.getVerified());

        return response;
    }

    // Check age eligibility
    private void checkAge(
            User user, SchemeRule rule,
            List<String> matched,
            List<String> unmatched,
            List<String> pending) {

        Integer minAge = rule.getMinAge();
        Integer maxAge = rule.getMaxAge();

        // No structured age restriction recorded
        if (minAge == null && maxAge == null) {
            return;
        }

        // User has not provided age
        if (user.getAge() == null) {
            pending.add("Age information required");
            return;
        }

        int age = user.getAge();

        if ((minAge != null && age < minAge)
                || (maxAge != null && age > maxAge)) {

            unmatched.add("Age requirement not satisfied");

        } else {
            matched.add("Age requirement satisfied");
        }
    }

    // Check state eligibility
    private void checkState(
            User user, SchemeRule rule,
            List<String> matched,
            List<String> unmatched,
            List<String> pending) {

        List<String> states = rule.getStates();

        // No structured state restriction recorded
        if (states == null || states.isEmpty()) {
            return;
        }

        // Scheme available across India according to stored rule
        for (String state : states) {

            if ("All".equalsIgnoreCase(state.trim())) {
                return;
            }
        }

        // User's state is missing
        if (user.getState() == null || user.getState().isBlank()) {
            pending.add("State information required");
            return;
        }

        boolean stateMatched = false;

        // Check whether user's state exists in scheme's state list
        for (String state : states) {

            if (state.trim().equalsIgnoreCase(user.getState().trim())) {
                stateMatched = true;
                break;
            }
        }

        if (stateMatched) {
            matched.add("State requirement satisfied");
        } else {
            unmatched.add("State requirement not satisfied");
        }
    }

    // Check income eligibility
    private void checkIncome(
            User user, SchemeRule rule,
            List<String> matched,
            List<String> unmatched,
            List<String> pending) {

        BigDecimal maxIncome = rule.getMaxIncome();
        String incomeType = rule.getIncomeType();

        // No maximum income recorded
        if (maxIncome == null) {
            return;
        }

        BigDecimal userIncome;

        if ("annual_family".equalsIgnoreCase(incomeType)) {

            userIncome = user.getFamilyIncome();

        } else if ("annual_individual".equalsIgnoreCase(incomeType)) {

            userIncome = user.getAnnualIncome();

        } else if ("annual_parental".equalsIgnoreCase(incomeType)) {

            pending.add("Parental income information required");
            return;

        } else {

            pending.add("Income type requires clarification");
            return;
        }

        // Income information missing
        if (userIncome == null) {
            pending.add("Income information required");
            return;
        }

        // Compare user's income with maximum allowed income
        if (userIncome.compareTo(maxIncome) <= 0) {

            matched.add("Income requirement satisfied");

        } else {

            unmatched.add("Income exceeds the stored limit");
        }
    }

    // Reusable method for gender, occupation and social category
    private void checkTextCondition(
            String userValue,
            String ruleValue,
            String fieldName,
            List<String> matched,
            List<String> unmatched,
            List<String> pending) {

        // No specific restriction recorded
        if (ruleValue == null
                || ruleValue.isBlank()
                || ruleValue.trim().equalsIgnoreCase("All")) {

            return;
        }

        // User has not provided the required information
        if (userValue == null || userValue.isBlank()) {

            pending.add(fieldName + " information required");
            return;
        }

        // Handle multiple accepted categories such as OBC/EBC
        String[] acceptedValues = ruleValue.split("/");

        for (String value : acceptedValues) {

            if (value.trim().equalsIgnoreCase(userValue.trim())) {

                matched.add(fieldName + " requirement satisfied");
                return;
            }
        }

        unmatched.add(fieldName + " requirement not satisfied");
    }
}