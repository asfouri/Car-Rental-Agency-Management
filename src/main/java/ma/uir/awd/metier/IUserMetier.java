package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

public interface IUserMetier {
    record Page(List<User> users, long total, int number) {}
    Page list(Long actor, String search, String role, int page);
    User get(Long actor, Long id);
    void save(Long actor, Long id, String first, String last, String email, String phone, String role, boolean active, String password);
    void delete(Long actor, Long id);
}
