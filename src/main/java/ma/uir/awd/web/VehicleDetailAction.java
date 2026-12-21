package ma.uir.awd.web;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.Equipment;
import ma.uir.awd.model.Vehicle;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;

public class VehicleDetailAction extends IdentifiedAction {
    private String start;
    private String end;
    private Vehicle vehicle;
    private Vehicle alternative;
    private List<Equipment> availableEquipment;

    @StrutsParameter
    public void setStart(String start) { this.start = start; }

    @StrutsParameter
    public void setEnd(String end) { this.end = end; }

    public Vehicle getVehicle() { return vehicle; }

    public Vehicle getAlternative() { return alternative; }

    public List<Equipment> getAvailableEquipment() { return availableEquipment; }

    @Override
    protected String run() {
        vehicle = Services.VEHICLES.publicVehicle(id());
        availableEquipment = Services.EQUIPMENT.active();
        if ("MAINTENANCE".equals(vehicle.getStatus())) alternative = suggestion();
        return SUCCESS;
    }

    // A car under maintenance cannot be booked: point to an identical copy, free on the
    // searched dates, or from today to tomorrow when no dates were given.
    private Vehicle suggestion() {
        try {
            LocalDate from = start == null || start.isBlank() ? LocalDate.now() : date(start);
            LocalDate to = end == null || end.isBlank() ? from.plusDays(1) : date(end);
            return Services.VEHICLES.freeSameModel(id(), from, to);
        } catch (BusinessException | DateTimeParseException ignored) {
            return null;
        }
    }
}
