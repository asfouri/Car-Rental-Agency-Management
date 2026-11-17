package ma.uir.awd.web.agent;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.MaintenanceRecord;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.time.LocalDate;
import java.util.List;

public class MaintenanceAction extends IdentifiedAction {
    private String performedOn;
    private String type;
    private String cost;
    private Integer mileage;
    private String notes;
    private Vehicle vehicle;
    private List<MaintenanceRecord> records;
    private LocalDate today;

    @StrutsParameter
    public void setDate(String performedOn) { this.performedOn = performedOn; }

    @StrutsParameter
    public void setType(String type) { this.type = type; }

    @StrutsParameter
    public void setCost(String cost) { this.cost = cost; }

    @StrutsParameter
    public void setMileage(Integer mileage) { this.mileage = mileage; }

    @StrutsParameter
    public void setNotes(String notes) { this.notes = notes; }

    public Vehicle getVehicle() { return vehicle; }

    public List<MaintenanceRecord> getRecords() { return records; }

    public LocalDate getToday() { return today; }

    @Override
    protected String run() {
        if ("agent-maintenance-save".equals(route())) {
            Services.MAINTENANCE.record(actor(), id(), date(performedOn), type, decimal(cost),
                    mileage, notes);
            flash("Opération de maintenance enregistrée.");
            return "saved";
        }
        return form();
    }

    public Long getVehicleId() { return id(); }

    private String form() {
        vehicle = Services.VEHICLES.get(actor(), id());
        records = Services.MAINTENANCE.forVehicle(actor(), id());
        today = LocalDate.now();
        return SUCCESS;
    }

    @Override
    protected String onError() {
        try {
            return form();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
    }
}
