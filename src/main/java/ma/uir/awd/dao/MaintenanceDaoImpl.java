package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

import static ma.uir.awd.dao.HibernateUtil.session;

public class MaintenanceDaoImpl implements IMaintenanceDao {
    public List<MaintenanceRecord> forVehicle(Long id) {
        return session().createQuery("""
                from MaintenanceRecord where vehicle.id = :id order by performedOn desc, id desc
                """, MaintenanceRecord.class).setParameter("id", id).list();
    }

    public void save(MaintenanceRecord record) { session().persist(record); }
}
