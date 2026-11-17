package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import static ma.uir.awd.metier.Validation.*;

public class MaintenanceMetierImpl extends TransactionalMetier implements IMaintenanceMetier {
    private final IMaintenanceDao maintenance;
    private final IVehiculeDao vehicles;
    private final IUserDao users;

    public MaintenanceMetierImpl(ITransactionDao transactions, IMaintenanceDao maintenance, IVehiculeDao vehicles, IUserDao users) {
        super(transactions);
        this.maintenance = maintenance;
        this.vehicles = vehicles;
        this.users = users;
    }

    public List<MaintenanceRecord> forVehicle(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "AGENT", "ADMIN");
            found(vehicles.find(id, false), "Le véhicule");
            return maintenance.forVehicle(id);
        });
    }

    public void record(Long actor, Long id, LocalDate date, String type, BigDecimal cost, Integer mileage, String notes) {
        inTransaction(() -> {
            User user = Accounts.active(users, actor, "AGENT", "ADMIN");
            Vehicle vehicle = found(vehicles.find(id, true), "Le véhicule");
            require(vehicle.isActive(), "Ce véhicule est archivé.");
            require(date != null && date.getYear() >= 1000 && !date.isAfter(LocalDate.now()), "La date de maintenance est invalide.");
            require(mileage != null && mileage >= 0, "Le kilométrage est invalide.");
            MaintenanceRecord record = new MaintenanceRecord();
            record.setVehicle(vehicle);
            record.setRecordedBy(user);
            record.setPerformedOn(date);
            record.setMaintenanceType(required(type, 100, "Le type"));
            record.setCost(money(cost, "9999999999.99", "Le coût"));
            record.setMileage(mileage);
            record.setNotes(optional(notes, 4000, "Les remarques"));
            record.setCreatedAt(LocalDateTime.now());
            maintenance.save(record);
            return null;
        });
    }
}
