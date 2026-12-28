package org.sid.Auth_service;

import java.security.SecureRandom;
import java.util.Base64;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

/** Secrets éphémères communs aux tests Spring de cette JVM. */
public abstract class TestSecrets {
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final String JWT_KEY = generateSecret();
    protected static final String INTERNAL_TOKEN = generateSecret();

    private static String generateSecret() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getEncoder().encodeToString(bytes);
    }

    @DynamicPropertySource
    static void registerSecrets(DynamicPropertyRegistry registry) {
        registry.add("app.jwt.secret", () -> JWT_KEY);
        registry.add("app.internal-token", () -> INTERNAL_TOKEN);
    }
}
