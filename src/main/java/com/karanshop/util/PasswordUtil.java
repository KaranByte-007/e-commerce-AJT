package com.karanshop.util;

import org.mindrot.jbcrypt.BCrypt;

import java.security.GeneralSecurityException;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public final class PasswordUtil {
    private static final int KEY_LENGTH = 256;

    private PasswordUtil() { }

    public static String hash(char[] password) {
        if (!isValidLength(password)) {
            throw new IllegalArgumentException("Password must be 8-72 UTF-8 bytes for BCrypt.");
        }
        return BCrypt.hashpw(new String(password), BCrypt.gensalt(12));
    }

    public static boolean isValidLength(char[] password) {
        return password != null && password.length >= 8
                && fitsBcryptLength(password);
    }

    private static boolean fitsBcryptLength(char[] password) {
        return password != null && new String(password).getBytes(StandardCharsets.UTF_8).length <= 72;
    }

    public static boolean verify(char[] password, String encoded) {
        if (encoded == null) return false;
        if (encoded.startsWith("$2a$") || encoded.startsWith("$2b$") || encoded.startsWith("$2y$")) {
            if (!fitsBcryptLength(password)) return false;
            try {
                return BCrypt.checkpw(new String(password), encoded);
            } catch (IllegalArgumentException ex) {
                return false;
            }
        }
        try {
            String[] parts = encoded.split(":", 3);
            if (parts.length != 3) return false;
            int iterations = Integer.parseInt(parts[0]);
            if (iterations < 1 || iterations > 1_000_000) return false;
            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] expected = Base64.getDecoder().decode(parts[2]);
            return java.security.MessageDigest.isEqual(expected, derive(password, salt, iterations));
        } catch (IllegalArgumentException ex) {
            return false;
        }
    }

    public static boolean needsRehash(String encoded) {
        return encoded != null && !encoded.startsWith("$2a$")
                && !encoded.startsWith("$2b$") && !encoded.startsWith("$2y$");
    }

    private static byte[] derive(char[] password, byte[] salt, int iterations) {
        PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, KEY_LENGTH);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException("Password hashing is unavailable", ex);
        } finally {
            spec.clearPassword();
        }
    }
}
