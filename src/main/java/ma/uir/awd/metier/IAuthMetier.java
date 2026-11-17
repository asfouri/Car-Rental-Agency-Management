package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Objects;

public interface IAuthMetier {
    Compte login(String email, String password);
    Compte account(Long id);
    void register(String first, String last, String email, String phone, String licence, String password, String confirmation);
}
