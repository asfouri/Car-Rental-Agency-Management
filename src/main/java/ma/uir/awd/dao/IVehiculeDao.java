package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.util.List;

public interface IVehiculeDao {
    Vehicle find(Long id, boolean lock);
    List<Vehicle> fleet();
    List<Vehicle> catalog(Long category, String fuel, String gearbox, BigDecimal min, BigDecimal max);
    List<Vehicle> sameModel(Long vehicleId);
    void save(Vehicle vehicle);
}
