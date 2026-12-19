package ma.uir.awd.web.client;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.Equipment;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.List;

public class ReservationClientAction extends IdentifiedAction {
    private String start;
    private String end;
    private Long[] selectedEquipment;
    private Vehicle vehicle;
    private Vehicle alternative;
    private List<Equipment> availableEquipment;

    @StrutsParameter
    public void setStart(String start) { this.start = start; }

    @StrutsParameter
    public void setEnd(String end) { this.end = end; }

    @StrutsParameter
    public void setEquipment(Long[] selectedEquipment) { this.selectedEquipment = selectedEquipment; }

    public Vehicle getVehicle() { return vehicle; }

    public Vehicle getAlternative() { return alternative; }

    public List<Equipment> getAvailableEquipment() { return availableEquipment; }

    @Override
    protected String run() {
        if ("client-cancel".equals(route())) {
            Services.RESERVATIONS.cancel(actor(), id());
            flash("Réservation annulée.");
            return SUCCESS;
        }
        Long[] selected = selectedEquipment;
        if (selected != null && selected.length > 100) throw new BusinessException("Trop d’équipements sélectionnés.");
        List<Long> equipment = selected == null ? List.of() : Arrays.asList(selected);
        Services.RESERVATIONS.book(actor(), id(), date(start), date(end), equipment);
        flash("Votre réservation est confirmée.");
        return SUCCESS;
    }

    @Override
    protected String onError() {
        if (!"client-book".equals(route())) return "error";
        try {
            vehicle = Services.VEHICLES.publicVehicle(id());
            availableEquipment = Services.EQUIPMENT.active();
            alternative = suggestion();
            return INPUT;
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
    }

    // Booking refused because this copy is taken: point to an identical copy free on the same dates.
    private Vehicle suggestion() {
        try {
            return Services.VEHICLES.freeSameModel(id(), date(start), date(end));
        } catch (BusinessException | NumberFormatException | DateTimeParseException ignored) {
            return null;
        }
    }
}
