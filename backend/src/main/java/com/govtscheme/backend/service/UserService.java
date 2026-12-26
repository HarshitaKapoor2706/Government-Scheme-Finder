package com.govtscheme.backend.service;

import com.govtscheme.backend.dto.ProfileUpdateRequest;
import com.govtscheme.backend.dto.ProfileResponse;
import com.govtscheme.backend.entity.User;
import com.govtscheme.backend.repository.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

@Service
public class UserService {

    private final UserRepository userRepository;

    // Constructor injection
    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // Find user using authenticated email
    private User findUser(String email) {

        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "User not found"));
    }

    // Retrieve user profile
    public ProfileResponse getProfile(String email) {

        User user = findUser(email);

        return convertToResponse(user);
    }

    // Update user profile
    public ProfileResponse updateProfile(
            String email, ProfileUpdateRequest request) {

        User user = findUser(email);

        // Update user information
        user.setAge(request.getAge());
        user.setGender(request.getGender());
        user.setState(request.getState());
        user.setAnnualIncome(request.getAnnualIncome());
        user.setFamilyIncome(request.getFamilyIncome());
        user.setOccupation(request.getOccupation());
        user.setSocialCategory(request.getSocialCategory());

        // Save updated information in MySQL
        User updatedUser = userRepository.save(user);

        return convertToResponse(updatedUser);
    }

    // Convert User entity into safe response DTO
    private ProfileResponse convertToResponse(User user) {

        ProfileResponse response = new ProfileResponse();

        response.setUserId(user.getUserId());
        response.setName(user.getName());
        response.setEmail(user.getEmail());
        response.setAge(user.getAge());
        response.setGender(user.getGender());
        response.setState(user.getState());
        response.setAnnualIncome(user.getAnnualIncome());
        response.setFamilyIncome(user.getFamilyIncome());
        response.setOccupation(user.getOccupation());
        response.setSocialCategory(user.getSocialCategory());

        return response;
    }
}