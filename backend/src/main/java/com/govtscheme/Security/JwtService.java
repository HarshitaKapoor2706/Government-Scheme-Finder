package com.govtscheme.backend.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.util.Date;

@Service
public class JwtService {

    // Read secret key from application.properties
    @Value("${jwt.secret}")
    private String secret;

    // Read token validity duration
    @Value("${jwt.expiration}")
    private long expiration;

    // Convert Base64 secret into a signing key
    private SecretKey getSigningKey() {

        byte[] keyBytes = Decoders.BASE64.decode(secret);

        return Keys.hmacShaKeyFor(keyBytes);
    }

    // Generate JWT after successful login
    public String generateToken(String email) {

        return Jwts.builder()

            // Store user identity
            .subject(email)

            // Store token creation time
            .issuedAt(new Date())

            // Set token expiration time
            .expiration(
                new Date(System.currentTimeMillis() + expiration)
            )

            // Sign token using secret key
            .signWith(getSigningKey(), Jwts.SIG.HS256)

            // Convert into JWT string
            .compact();
    }

    // Verify signature and extract token payload
    private Claims extractClaims(String token) {

        return Jwts.parser()
            .verifyWith(getSigningKey())
            .build()
            .parseSignedClaims(token)
            .getPayload();
    }

    // Extract email from JWT
    public String extractEmail(String token) {

        return extractClaims(token).getSubject();
    }

    // Check whether token is valid
    public boolean isTokenValid(String token) {

        try {

            // Verify signature and expiration
            extractClaims(token);

            return true;

        } catch (JwtException | IllegalArgumentException e) {

            // Invalid, modified or expired token
            return false;
        }
    }
}