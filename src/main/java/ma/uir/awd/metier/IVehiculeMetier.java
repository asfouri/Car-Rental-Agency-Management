package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;

public interface IVehiculeMetier {
    record Search(Long category, String fuel, String gearbox, BigDecimal min, BigDecimal max, LocalDate start, LocalDate end) {}
    record Details(Long category, String brand, String model, String plate, String fuel, String gearbox,
                   Integer seats, BigDecimal rate, Integer mileage, boolean maintenance, String photo) {}
    List<Vehicle> search(Search filter);
    Vehicle publicVehicle(Long id);
    Vehicle freeSameModel(Long id, LocalDate start, LocalDate end);
    List<Vehicle> fleet(Long actor);
    Vehicle get(Long actor, Long id);
    void save(Long actor, Long id, Details input);
    void delete(Long actor, Long id);
}
