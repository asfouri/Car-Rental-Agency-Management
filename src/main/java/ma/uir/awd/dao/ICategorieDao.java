package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

public interface ICategorieDao {
    VehicleCategory find(Long id);
    List<VehicleCategory> list(boolean activeOnly);
    long vehicleCount(Long id);
    void save(VehicleCategory category);
    void delete(VehicleCategory category);
}
