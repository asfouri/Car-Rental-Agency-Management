package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Objects;
import org.mindrot.jbcrypt.BCrypt;

import static ma.uir.awd.metier.Validation.*;

public class AuthMetierImpl extends TransactionalMetier implements IAuthMetier {
    private final IUserDao users;

    public AuthMetierImpl(ITransactionDao transactions, IUserDao users) {
        super(transactions);
        this.users = users;
    }

    private static final String DUMMY_HASH = BCrypt.hashpw("autoloc-placeholder", BCrypt.gensalt(10));

    public Compte login(String email, String password) {
        String normalized = Validation.email(email);
        require(password != null && password.indexOf(0) < 0 && password.getBytes(StandardCharsets.UTF_8).length <= 72,
                "Identifiants incorrects.");
        return inTransaction(() -> {
            User user = users.byEmail(normalized);
            String hash = user == null ? DUMMY_HASH : user.getPasswordHash();
            boolean valid = BCrypt.checkpw(password, hash);
            require(valid && user != null && user.isActive(), "Identifiants incorrects.");
            return Compte.from(user);
        });
    }

    public Compte account(Long id) {
        return inTransaction(() -> {
            User user = users.find(id);
            return user != null && user.isActive() ? Compte.from(user) : null;
        });
    }

    public void register(String first, String last, String email, String phone, String licence, String password, String confirmation) {
        require(Objects.equals(password, confirmation), "Les mots de passe ne correspondent pas.");
        String hash = Accounts.hash(password);
        inTransaction(() -> {
            User user = new User();
            Accounts.identity(users, user, first, last, email, phone);
            user.setCreatedAt(LocalDateTime.now());
            user.setPasswordHash(hash);
            user.getRoles().add(found(users.role("CUSTOMER"), "Le rôle client"));
            users.save(user);
            Accounts.customerProfile(users, user, licence);
            return null;
        });
    }
}
