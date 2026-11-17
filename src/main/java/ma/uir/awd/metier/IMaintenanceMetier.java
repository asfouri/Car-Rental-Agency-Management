package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public interface IMaintenanceMetier {
    List<MaintenanceRecord> forVehicle(Long actor, Long id);
    void record(Long actor, Long id, LocalDate date, String type, BigDecimal cost, Integer mileage, String notes);
}
