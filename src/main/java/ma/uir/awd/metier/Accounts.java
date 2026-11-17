package ma.uir.awd.metier;

import ma.uir.awd.dao.IUserDao;
import ma.uir.awd.model.CustomerProfile;
import ma.uir.awd.model.User;
import org.mindrot.jbcrypt.BCrypt;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Locale;

import static ma.uir.awd.metier.Validation.*;

final class Accounts {
    private Accounts() {}

    static User active(IUserDao users, Long id, String... roles) {
        User user = users.find(id);
        authorize(user != null && user.isActive());
        for (String role : roles) {
            if (user.getRoles().stream().anyMatch(item -> role.equals(item.getCode()))) return user;
        }
        throw new AccessDeniedException();
    }

    static void identity(IUserDao users, User user, String first, String last, String address, String phone) {
        user.setFirstName(required(first, 80, "Le prénom"));
        user.setLastName(required(last, 80, "Le nom"));
        String normalized = email(address);
        User existing = users.byEmail(normalized);
        require(existing == null || existing.getId().equals(user.getId()), "Cette adresse email est déjà utilisée.");
        user.setEmail(normalized);
        user.setPhone(optional(phone, 30, "Le téléphone"));
        user.setUpdatedAt(LocalDateTime.now());
    }

    static String hash(String password) {
        require(password != null && password.length() >= 8 && password.indexOf(0) < 0 &&
                password.getBytes(StandardCharsets.UTF_8).length <= 72, "Mot de passe invalide (8 caractères minimum, 72 octets maximum).");
        return BCrypt.hashpw(password, BCrypt.gensalt(12));
    }

    static void customerProfile(IUserDao users, User user, String drivingLicence) {
        CustomerProfile profile = users.profile(user.getId());
        boolean newProfile = profile == null;
        if (newProfile) {
            profile = new CustomerProfile();
            profile.setUser(user);
        }
        if (drivingLicence != null) {
            String licence = optional(drivingLicence, 80, "Le numéro de permis");
            if (licence != null) {
                licence = licence.toUpperCase(Locale.ROOT);
                CustomerProfile existing = users.byLicence(licence);
                require(existing == null || existing.getId().equals(user.getId()), "Ce numéro de permis est déjà utilisé.");
            }
            profile.setDrivingLicenceNo(licence);
        }
        if (newProfile) users.saveProfile(profile);
    }
}
