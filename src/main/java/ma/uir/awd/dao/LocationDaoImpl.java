package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import org.hibernate.Hibernate;
import javax.persistence.LockModeType;
import java.util.HashSet;

import static ma.uir.awd.dao.HibernateUtil.session;

public class LocationDaoImpl implements ILocationDao {
    public Long vehicleId(Long rental) {
        return session().createQuery("select reservation.vehicle.id from Rental where id = :id", Long.class)
                .setParameter("id", rental).uniqueResult();
    }

    public Rental find(Long id, boolean lock) {
        Rental rental = lock ? session().find(Rental.class, id, LockModeType.PESSIMISTIC_WRITE)
                : session().find(Rental.class, id);
        if (rental != null) Hibernate.initialize(rental.getReservation().getEquipmentLines());
        return rental;
    }

    public boolean hasActiveRental(Long vehicle) {
        return !session().createQuery("""
                select id from Rental where status = 'ACTIVE' and reservation.vehicle.id = :vehicle
                """, Long.class).setParameter("vehicle", vehicle).setMaxResults(1).list().isEmpty();
    }

    public List<Rental> active(Long agent) {
        return session().createQuery("""
                from Rental r where r.status = 'ACTIVE' and (:agent is null or r.pickupAgent.id = :agent)
                order by r.reservation.plannedReturnDate, r.id
                """, Rental.class).setParameter("agent", agent).list();
    }

    // Overdue = still out after its planned return day, the same rule the dashboards use.
    // A car due back today is not late: like any booking ending today, it can be booked from today.
    public Set<Long> overdueVehicles(LocalDate today) {
        return new HashSet<>(session().createQuery("""
                select r.reservation.vehicle.id from Rental r where r.status = 'ACTIVE'
                and r.reservation.plannedReturnDate < :today
                """, Long.class).setParameter("today", today).list());
    }

    public List<Rental> history(Long agent) {
        return session().createQuery("""
                from Rental r where (:agent is null or r.pickupAgent.id = :agent or r.returnAgent.id = :agent)
                order by r.pickupAt desc, r.id desc
                """, Rental.class).setParameter("agent", agent).list();
    }

    public List<VehiclePopularity> vehiclePopularity() {
        return session().createQuery("""
                select r.reservation.vehicle.id, count(r.id) from Rental r
                group by r.reservation.vehicle.id order by count(r.id) desc
                """, Object[].class).list().stream()
                .map(row -> new VehiclePopularity((Long) row[0], (Long) row[1])).toList();
    }

    public void save(Rental rental) { session().persist(rental); }
}
