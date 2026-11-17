package ma.uir.awd.web.agent;

import ma.uir.awd.model.Rental;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;

import java.time.LocalDate;
import java.util.List;

public class ReservationAgentAction extends BaseAction {
    private LocalDate today;
    private List<Rental> history;
    private List<Rental> rentals;
    private List<Reservation> reservations;
    private String route;

    public LocalDate getToday() { return today; }

    public List<Rental> getHistory() { return history; }

    public List<Rental> getRentals() { return rentals; }

    public List<Reservation> getReservations() { return reservations; }

    public String getRoute() { return route; }

    @Override
    protected String run() {
        today = LocalDate.now();
        switch (route()) {
            case "agent-history" -> history = Services.RENTALS.history(actor());
            case "agent-rentals" -> rentals = Services.RENTALS.active(actor());
            default -> reservations = Services.RESERVATIONS.confirmed(actor());
        }
        route = route();
        return SUCCESS;
    }
}
