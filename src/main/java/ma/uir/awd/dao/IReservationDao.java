package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public interface IReservationDao {
    Long vehicleId(Long reservation);
    Reservation find(Long id, boolean lock);
    List<Reservation> byCustomer(Long id);
    List<Reservation> confirmed();
    Set<Long> overlapping(LocalDate start, LocalDate end);
    boolean overlaps(Long vehicle, LocalDate start, LocalDate end);
    boolean hasConfirmedBookings(Long vehicle, LocalDate from);
    boolean customerHasOpenBookings(Long customer);
    void save(Reservation reservation);
}
