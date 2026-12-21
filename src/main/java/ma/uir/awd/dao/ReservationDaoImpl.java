package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import org.hibernate.Hibernate;
import javax.persistence.LockModeType;
import java.util.HashSet;

import static ma.uir.awd.dao.HibernateUtil.session;

public class ReservationDaoImpl implements IReservationDao {
    public Long vehicleId(Long reservation) {
        return session().createQuery("select vehicle.id from Reservation where id = :id", Long.class)
                .setParameter("id", reservation).uniqueResult();
    }

    public Reservation find(Long id, boolean lock) {
        Reservation reservation = lock ? session().find(Reservation.class, id, LockModeType.PESSIMISTIC_WRITE)
                : session().find(Reservation.class, id);
        if (reservation != null) Hibernate.initialize(reservation.getEquipmentLines());
        return reservation;
    }

    public List<Reservation> byCustomer(Long id) {
        return session().createQuery("""
                select distinct r from Reservation r left join fetch r.equipmentLines
                where r.customer.id = :id order by r.pickupDate desc, r.id desc
                """, Reservation.class).setParameter("id", id).list();
    }

    public List<Reservation> confirmed() {
        return session().createQuery("from Reservation where status = 'CONFIRMED' order by pickupDate, id",
                Reservation.class).list();
    }

    private static final String OVERLAP = """
             from Reservation r where r.status in ('CONFIRMED', 'PICKED_UP')
             and r.pickupDate < :end and r.plannedReturnDate > :start
            """;

    public Set<Long> overlapping(LocalDate start, LocalDate end) {
        return new HashSet<>(session().createQuery("select distinct r.vehicle.id" + OVERLAP, Long.class)
                .setParameter("start", start).setParameter("end", end).list());
    }

    public boolean overlaps(Long vehicle, LocalDate start, LocalDate end) {
        return !session().createQuery("select r.id" + OVERLAP + " and r.vehicle.id = :vehicle", Long.class)
                .setParameter("start", start).setParameter("end", end).setParameter("vehicle", vehicle)
                .setMaxResults(1).list().isEmpty();
    }

    public boolean hasConfirmedBookings(Long vehicle, LocalDate from) {
        return !session().createQuery("""
                select id from Reservation where vehicle.id = :vehicle and status = 'CONFIRMED'
                and plannedReturnDate > :from
                """, Long.class).setParameter("vehicle", vehicle).setParameter("from", from)
                .setMaxResults(1).list().isEmpty();
    }

    public boolean customerHasOpenBookings(Long customer) {
        return !session().createQuery("""
                select id from Reservation where customer.id = :customer and status in ('CONFIRMED', 'PICKED_UP')
                """, Long.class).setParameter("customer", customer).setMaxResults(1).list().isEmpty();
    }

    public void save(Reservation reservation) { session().persist(reservation); }
}
