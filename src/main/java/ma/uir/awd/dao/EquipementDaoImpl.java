package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

import static ma.uir.awd.dao.HibernateUtil.session;

public class EquipementDaoImpl implements IEquipementDao {
    public Equipment find(Long id) { return session().find(Equipment.class, id); }

    public List<Equipment> list(boolean activeOnly) {
        return session().createQuery("from Equipment where :all = true or active = true order by name",
                Equipment.class).setParameter("all", !activeOnly).list();
    }

    public void save(Equipment equipment) { session().persist(equipment); }
}
