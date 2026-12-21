package ma.uir.awd.web.agent;

import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;

public class ReservationCancelAction extends IdentifiedAction {
    @Override
    protected String run() {
        Services.RESERVATIONS.cancelByAgency(actor(), id());
        flash("Réservation R-" + id() + " annulée.");
        return SUCCESS;
    }
}
