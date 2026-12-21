package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashSet;
import java.util.List;

public interface IReservationMetier {
    List<Reservation> mine(Long actor);
    List<Reservation> confirmed(Long actor);
    Reservation forPickup(Long actor, Long id);
    Long book(Long actor, Long vehicle, LocalDate start, LocalDate end, List<Long> equipment);
    void cancel(Long actor, Long id);
    void cancelByAgency(Long actor, Long id);
}
