package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

import static ma.uir.awd.dao.HibernateUtil.session;

public class CategorieDaoImpl implements ICategorieDao {
    public VehicleCategory find(Long id) { return session().find(VehicleCategory.class, id); }

    public List<VehicleCategory> list(boolean activeOnly) {
        return session().createQuery("from VehicleCategory where :all = true or active = true order by name",
                VehicleCategory.class).setParameter("all", !activeOnly).list();
    }

    public long vehicleCount(Long id) {
        return session().createQuery("select count(v) from Vehicle v where v.category.id = :id", Long.class)
                .setParameter("id", id).getSingleResult();
    }

    public void save(VehicleCategory category) { session().persist(category); }
    public void delete(VehicleCategory category) { session().remove(category); }
}
