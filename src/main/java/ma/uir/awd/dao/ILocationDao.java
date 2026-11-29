package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public interface ILocationDao {
    record VehiclePopularity(Long vehicleId, long rentalCount) {}

    Long vehicleId(Long rental);
    Rental find(Long id, boolean lock);
    boolean hasActiveRental(Long vehicle);
    List<Rental> active(Long agent);
    Set<Long> overdueVehicles(LocalDate today);
    List<Rental> history(Long agent);
    List<VehiclePopularity> vehiclePopularity();
    void save(Rental rental);
}
