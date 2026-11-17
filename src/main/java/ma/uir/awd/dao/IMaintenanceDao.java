package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

public interface IMaintenanceDao {
    List<MaintenanceRecord> forVehicle(Long id);
    void save(MaintenanceRecord record);
}
