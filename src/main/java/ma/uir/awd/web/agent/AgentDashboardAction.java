package ma.uir.awd.web.agent;

import ma.uir.awd.model.Rental;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;

import java.time.LocalDate;
import java.util.List;

public class AgentDashboardAction extends BaseAction {
    private LocalDate today;
    private List<Reservation> pickups;
    private List<Rental> rentals;
    private long upcomingPickups;
    private long lateRentals;
    private long availableVehicles;
    private int activeRentalCount;

    public LocalDate getToday() { return today; }
    public List<Reservation> getPickups() { return pickups; }
    public List<Rental> getRentals() { return rentals; }
    public long getUpcomingPickups() { return upcomingPickups; }
    public long getLateRentals() { return lateRentals; }
    public long getAvailableVehicles() { return availableVehicles; }
    public int getActiveRentalCount() { return activeRentalCount; }

    @Override
    protected String run() {
        today = LocalDate.now();
        List<Reservation> confirmed = Services.RESERVATIONS.confirmed(actor());
        upcomingPickups = confirmed.stream().filter(r -> !r.getPickupDate().isBefore(today)).count();
        pickups = confirmed.stream().filter(r -> !r.getPickupDate().isBefore(today)).limit(5).toList();
        rentals = Services.RENTALS.active(actor());
        activeRentalCount = rentals.size();
        lateRentals = rentals.stream().filter(r -> today.isAfter(r.getReservation().getPlannedReturnDate())).count();
        availableVehicles = Services.VEHICLES.fleet(actor()).stream()
                .filter(v -> "AVAILABLE".equals(v.getStatus())).count();
        return SUCCESS;
    }
}
