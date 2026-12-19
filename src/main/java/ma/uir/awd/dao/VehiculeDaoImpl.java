package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.util.List;
import javax.persistence.LockModeType;

import static ma.uir.awd.dao.HibernateUtil.session;

public class VehiculeDaoImpl implements IVehiculeDao {
    public Vehicle find(Long id, boolean lock) {
        return lock ? session().find(Vehicle.class, id, LockModeType.PESSIMISTIC_WRITE)
                : session().find(Vehicle.class, id);
    }

    public List<Vehicle> fleet() {
        return session().createQuery("from Vehicle where active = true order by brand, model, id", Vehicle.class).list();
    }

    public List<Vehicle> catalog(Long category, String fuel, String gearbox, BigDecimal min, BigDecimal max) {
        return session().createQuery("""
                from Vehicle v where v.active = true and v.category.active = true
                and (:category is null or v.category.id = :category)
                and (:fuel is null or v.fuelType = :fuel)
                and (:gearbox is null or v.gearbox = :gearbox)
                and (:min is null or v.dailyRate >= :min) and (:max is null or v.dailyRate <= :max)
                order by v.brand, v.model, v.id
                """, Vehicle.class).setParameter("category", category).setParameter("fuel", fuel)
                .setParameter("gearbox", gearbox).setParameter("min", min).setParameter("max", max).list();
    }

    // Other active copies of the same brand, model and category as the given vehicle.
    public List<Vehicle> sameModel(Long vehicleId) {
        return session().createQuery("""
                from Vehicle v where v.active = true and v.id <> :id and exists (
                    select x.id from Vehicle x where x.id = :id and x.brand = v.brand
                    and x.model = v.model and x.category = v.category)
                order by v.dailyRate, v.id
                """, Vehicle.class).setParameter("id", vehicleId).list();
    }

    public void save(Vehicle vehicle) { session().persist(vehicle); }
}
