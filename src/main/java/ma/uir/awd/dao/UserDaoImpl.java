package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

import static ma.uir.awd.dao.HibernateUtil.session;

public class UserDaoImpl implements IUserDao {
    public User find(Long id) { return session().find(User.class, id); }

    public User byEmail(String email) {
        return session().createQuery("from User where email = :email", User.class)
                .setParameter("email", email).uniqueResult();
    }

    public Role role(String code) {
        return session().createQuery("from Role where code = :code", Role.class)
                .setParameter("code", code).uniqueResult();
    }

    public CustomerProfile profile(Long id) { return session().find(CustomerProfile.class, id); }

    public CustomerProfile byLicence(String licence) {
        return session().createQuery("from CustomerProfile where drivingLicenceNo = :licence", CustomerProfile.class)
                .setParameter("licence", licence).uniqueResult();
    }

    private static final String FILTER = """
            from User u
            where (:search = '' or lower(concat(u.firstName, ' ', u.lastName, ' ', u.email)) like :pattern)
            and (:role = '' or exists (
                select 1 from User matchedUser join matchedUser.roles r where matchedUser.id = u.id and r.code = :role
            ))
            """;

    private <T> org.hibernate.query.Query<T> filter(String hql, Class<T> type, String search, String role) {
        return session().createQuery(hql, type).setParameter("search", search)
                .setParameter("pattern", "%" + search + "%").setParameter("role", role);
    }

    public List<User> list(String search, String role, int offset, int limit) {
        return filter(FILTER + " order by u.lastName, u.firstName, u.id", User.class, search, role)
                .setFirstResult(offset).setMaxResults(limit).list();
    }

    public long count(String search, String role) {
        return filter("select count(u) " + FILTER, Long.class, search, role).getSingleResult();
    }

    public void save(User user) { session().persist(user); }
    public void saveProfile(CustomerProfile profile) { session().persist(profile); }
    public void deleteProfile(CustomerProfile profile) { session().remove(profile); }
    public void delete(User user) { session().remove(user); }
}
