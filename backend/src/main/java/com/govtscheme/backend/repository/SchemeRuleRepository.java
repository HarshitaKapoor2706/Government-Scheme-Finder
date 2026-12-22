package com.govtscheme.backend.repository;

import com.govtscheme.backend.entity.SchemeRule;
import org.springframework.data.jpa.repository.JpaRepository;

// Performs database operations on scheme_rules
public interface SchemeRuleRepository
        extends JpaRepository<SchemeRule, Integer> {

}