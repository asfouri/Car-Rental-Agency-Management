package ma.uir.awd.metier;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.Locale;
import java.util.Objects;

final class Validation {
    private Validation() {}

    static void require(boolean condition, String message) {
        if (!condition) throw new BusinessException(message);
    }

    static void authorize(boolean allowed) {
        if (!allowed) throw new AccessDeniedException();
    }

    static <T> T found(T object, String label) {
        require(object != null, label + " introuvable.");
        return object;
    }

    static String optional(String value, int max, String label) {
        String normalized = value == null ? "" : value.strip();
        require(normalized.length() <= max, label + " dépasse " + max + " caractères.");
        return normalized.isEmpty() ? null : normalized;
    }

    static String required(String value, int max, String label) {
        String normalized = optional(value, max, label);
        require(normalized != null, label + " est obligatoire.");
        return normalized;
    }

    static String email(String value) {
        String email = required(value, 254, "L’adresse email").toLowerCase(Locale.ROOT);
        require(email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+"), "Adresse email invalide.");
        return email;
    }

    static String choice(String value, String label, String... options) {
        for (String option : options) if (Objects.equals(value, option)) return option;
        throw new BusinessException(label + " invalide.");
    }

    static BigDecimal money(BigDecimal value, String max, String label) {
        require(value != null && value.signum() >= 0 && value.compareTo(new BigDecimal(max)) <= 0,
                label + " hors limites.");
        require(value.stripTrailingZeros().scale() <= 2, label + " accepte deux décimales au maximum.");
        return value.setScale(2, RoundingMode.UNNECESSARY);
    }

    static void dates(LocalDate start, LocalDate end) {
        require(start != null && end != null && start.getYear() >= 1000 && end.getYear() <= 9999
                        && end.isAfter(start),
                "La date de retour doit être postérieure à la date de départ.");
    }
}
