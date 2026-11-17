package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public interface ILocationMetier {
    List<Rental> active(Long actor);
    List<Rental> history(Long actor);
    Rental forReturn(Long actor, Long id);
    Long pickup(Long actor, Long reservationId, Integer mileage, BigDecimal fuel, String notes);
    Long returnVehicle(Long actor, Long rentalId, LocalDateTime returnedAt, Integer mileage, BigDecimal fuel);
}
