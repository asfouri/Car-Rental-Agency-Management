package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

import static ma.uir.awd.metier.Validation.*;

public class UserMetierImpl extends TransactionalMetier implements IUserMetier {
    private final IUserDao users;
    private final IReservationDao reservations;

    public UserMetierImpl(ITransactionDao transactions, IUserDao users, IReservationDao reservations) {
        super(transactions);
        this.users = users;
        this.reservations = reservations;
    }

    public Page list(Long actor, String search, String role, int page) {
        String term = optional(search, 254, "La recherche");
        String filter = optional(role, 20, "Le rôle");
        if (filter != null) choice(filter, "Le rôle", "ADMIN", "AGENT", "CUSTOMER");
        String query = term == null ? "" : term.toLowerCase(Locale.ROOT);
        String code = filter == null ? "" : filter;
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            long total = users.count(query, code);
            int number = Math.max(1, Math.min(page, (int) ((total + 19) / 20)));
            return new Page(users.list(query, code, (number - 1) * 20, 20), total, number);
        });
    }

    public User get(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return found(users.find(id), "L’utilisateur");
        });
    }

    public void save(Long actor, Long id, String first, String last, String email, String phone,
                     String role, boolean active, String password) {
        choice(role, "Le rôle", "ADMIN", "AGENT", "CUSTOMER");
        require(!Objects.equals(actor, id) || (active && "ADMIN".equals(role)),
                "Vous devez conserver votre compte administrateur actif.");
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            User user = id == null ? new User() : found(users.find(id), "L’utilisateur");
            Accounts.identity(users, user, first, last, email, phone);
            // A customer with a booking or a car out would lose access to it under another role.
            boolean wasCustomer = user.getRoles().stream().anyMatch(r -> "CUSTOMER".equals(r.getCode()));
            if (id != null && wasCustomer && !"CUSTOMER".equals(role)) {
                require(!reservations.customerHasOpenBookings(id),
                        "Ce client a une réservation ou une location en cours : changez son rôle une fois celles-ci terminées.");
            }
            user.setActive(active);
            if (id == null || (password != null && !password.isEmpty())) user.setPasswordHash(Accounts.hash(password));
            user.getRoles().clear();
            user.getRoles().add(found(users.role(role), "Le rôle"));
            if (id == null) {
                user.setCreatedAt(LocalDateTime.now());
                users.save(user);
            }
            if ("CUSTOMER".equals(role)) {
                Accounts.customerProfile(users, user, null);
            } else {
                CustomerProfile profile = users.profile(user.getId());
                if (profile != null) users.deleteProfile(profile);
            }
            return null;
        });
    }

    public void delete(Long actor, Long id) {
        require(!Objects.equals(actor, id), "Vous ne pouvez pas supprimer votre compte.");
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            User user = found(users.find(id), "L’utilisateur");
            CustomerProfile profile = users.profile(id);
            if (profile != null) users.deleteProfile(profile);
            users.delete(user);
            return null;
        }, "Cet utilisateur est lié à un historique. Désactivez son compte.");
    }
}
