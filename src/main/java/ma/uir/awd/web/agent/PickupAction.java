package ma.uir.awd.web.agent;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

public class PickupAction extends IdentifiedAction {
    private Integer mileage;
    private String fuel;
    private String notes;
    private Reservation reservation;

    @StrutsParameter
    public void setMileage(Integer mileage) { this.mileage = mileage; }

    @StrutsParameter
    public void setFuel(String fuel) { this.fuel = fuel; }

    @StrutsParameter
    public void setNotes(String notes) { this.notes = notes; }

    public Reservation getReservation() { return reservation; }

    @Override
    protected String run() {
        if ("agent-pickup".equals(route())) return form();
        Services.RENTALS.pickup(actor(), id(), mileage, decimal(fuel), notes);
        flash("Contrat de location créé. Le véhicule est loué.");
        return SUCCESS;
    }

    private String form() {
        reservation = Services.RESERVATIONS.forPickup(actor(), id());
        return INPUT;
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
