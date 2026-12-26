package util;

import java.math.BigDecimal;
import java.sql.Date;
import java.util.regex.Pattern;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Input validation, XSS escaping, CSRF token management, and flash messaging helpers.
 */
public final class ValidationUtil {

    public static final String CSRF_ATTR = "csrfToken";
    public static final String FLASH_SUCCESS = "flashSuccess";
    public static final String FLASH_ERROR = "flashError";
    public static final String FLASH_INFO = "flashInfo";

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^[0-9+\\-\\s()]{8,20}$");

    private ValidationUtil() {
        // Utility class
    }

    public static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    public static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    public static String truncate(String s, int maxLen) {
        String clean = trim(s);
        return clean.length() > maxLen ? clean.substring(0, maxLen) : clean;
    }

    public static boolean isValidEmail(String email) {
        return !isBlank(email) && email.length() <= 150 && EMAIL_PATTERN.matcher(email.trim()).matches();
    }

    public static boolean isValidPhone(String phone) {
        return !isBlank(phone) && PHONE_PATTERN.matcher(phone.trim()).matches();
    }

    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= 8 && password.length() <= 128;
    }

    public static int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(trim(value));
        } catch (NumberFormatException ex) {
            return defaultValue;
        }
    }

    public static Integer parseOptionalInt(String value) {
        String clean = trim(value);
        if (clean.isEmpty()) {
            return null;
        }
        try {
            return Integer.valueOf(clean);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    public static BigDecimal parseBigDecimal(String value) {
        String clean = trim(value).replace(",", "");
        if (clean.isEmpty()) {
            return null;
        }
        try {
            return new BigDecimal(clean);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    public static Date parseDate(String value) {
        String clean = trim(value);
        if (clean.isEmpty()) {
            return null;
        }
        try {
            return Date.valueOf(clean);
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    /**
     * Escapes special HTML characters to defend against reflected and stored XSS.
     */
    public static String escapeHtml(String input) {
        if (input == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(input.length() + 16);
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '&':
                    sb.append("&amp;");
                    break;
                case '<':
                    sb.append("&lt;");
                    break;
                case '>':
                    sb.append("&gt;");
                    break;
                case '"':
                    sb.append("&quot;");
                    break;
                case '\'':
                    sb.append("&#x27;");
                    break;
                default:
                    sb.append(c);
            }
        }
        return sb.toString();
    }

    /**
     * Ensures a CSRF token exists in the user's session and returns it.
     */
    public static String ensureCsrfToken(HttpSession session) {
        Object token = session.getAttribute(CSRF_ATTR);
        if (token instanceof String && !((String) token).isEmpty()) {
            return (String) token;
        }
        String newToken = PasswordUtil.generateToken(24);
        session.setAttribute(CSRF_ATTR, newToken);
        return newToken;
    }

    /**
     * Verifies the submitted CSRF token against the session token.
     */
    public static boolean isValidCsrf(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return false;
        }
        Object expected = session.getAttribute(CSRF_ATTR);
        String submitted = request.getParameter("csrfToken");
        if (submitted == null || submitted.isEmpty()) {
            submitted = request.getHeader("X-CSRF-Token");
        }
        return expected instanceof String && submitted != null && expected.equals(submitted);
    }

    public static void setSuccess(HttpServletRequest request, String message) {
        request.getSession().setAttribute(FLASH_SUCCESS, message);
    }

    public static void setError(HttpServletRequest request, String message) {
        request.getSession().setAttribute(FLASH_ERROR, message);
    }

    public static void setInfo(HttpServletRequest request, String message) {
        request.getSession().setAttribute(FLASH_INFO, message);
    }

    /**
     * Returns a safe relative redirect target (prevents open redirects).
     */
    public static String safeRedirect(String candidate, String fallback) {
        if (isBlank(candidate)) {
            return fallback;
        }
        String trimmed = candidate.trim();
        if (trimmed.contains("://") || trimmed.startsWith("//") || trimmed.contains("\\")) {
            return fallback;
        }
        return trimmed.startsWith("/") ? trimmed : fallback;
    }

    /**
     * Generates a 1-2 character uppercase initials badge from a full name.
     */
    public static String getInitials(String fullName) {
        if (isBlank(fullName)) {
            return "ST";
        }
        String[] parts = fullName.trim().split("\\s+");
        if (parts.length == 1) {
            return parts[0].substring(0, Math.min(2, parts[0].length())).toUpperCase();
        }
        return ("" + parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
    }
}
