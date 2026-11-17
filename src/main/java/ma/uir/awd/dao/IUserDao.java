package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

public interface IUserDao {
    User find(Long id);
    User byEmail(String email);
    Role role(String code);
    CustomerProfile profile(Long id);
    CustomerProfile byLicence(String licence);
    List<User> list(String search, String role, int offset, int limit);
    long count(String search, String role);
    void save(User user);
    void saveProfile(CustomerProfile profile);
    void deleteProfile(CustomerProfile profile);
    void delete(User user);
}
