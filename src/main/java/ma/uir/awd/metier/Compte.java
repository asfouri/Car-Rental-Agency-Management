package ma.uir.awd.metier;

import ma.uir.awd.model.Role;
import ma.uir.awd.model.User;
import java.io.Serializable;
import java.util.Set;
import java.util.stream.Collectors;

public record Compte(Long id, String fullName, Set<String> roles) implements Serializable {
    public Compte {
        roles = Set.copyOf(roles);
    }

    static Compte from(User user) {
        return new Compte(user.getId(), user.getFullName(),
                user.getRoles().stream().map(Role::getCode).collect(Collectors.toSet()));
    }

    public boolean isAdmin() { return roles.contains("ADMIN"); }
    public boolean isAgent() { return roles.contains("AGENT"); }
    public boolean isCustomer() { return roles.contains("CUSTOMER"); }
    public Long getId() { return id; }
    public String getFullName() { return fullName; }
}
