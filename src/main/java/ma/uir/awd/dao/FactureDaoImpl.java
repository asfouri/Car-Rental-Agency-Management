package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDateTime;
import java.util.List;
import org.hibernate.Hibernate;

import static ma.uir.awd.dao.HibernateUtil.session;

public class FactureDaoImpl implements IFactureDao {
    public Invoice find(Long id) {
        Invoice invoice = session().find(Invoice.class, id);
        if (invoice != null) Hibernate.initialize(invoice.getRental().getReservation().getEquipmentLines());
        return invoice;
    }

    public List<Invoice> byCustomer(Long id) {
        return session().createQuery("""
                from Invoice i where i.rental.reservation.customer.id = :id order by i.issuedAt desc, i.id desc
                """, Invoice.class).setParameter("id", id).list();
    }

    public List<Invoice> forPeriod(LocalDateTime start, LocalDateTime end) {
        return session().createQuery("""
                from Invoice where issuedAt >= :start and issuedAt < :end
                """, Invoice.class).setParameter("start", start).setParameter("end", end).list();
    }

    public void save(Invoice invoice) { session().persist(invoice); }
}
