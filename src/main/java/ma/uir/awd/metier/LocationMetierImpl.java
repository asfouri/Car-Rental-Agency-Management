package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import static ma.uir.awd.metier.Validation.*;

public class LocationMetierImpl extends TransactionalMetier implements ILocationMetier {
    private final IVehiculeDao vehicles;
    private final IReservationDao reservations;
    private final IUserDao users;
    private final ILocationDao rentals;
    private final IFactureDao invoices;
    private final IParametreDao settings;

    public LocationMetierImpl(ITransactionDao transactions, IVehiculeDao vehicles, IReservationDao reservations,
                              IUserDao users, ILocationDao rentals, IFactureDao invoices, IParametreDao settings) {
        super(transactions);
        this.vehicles = vehicles;
        this.reservations = reservations;
        this.users = users;
        this.rentals = rentals;
        this.invoices = invoices;
        this.settings = settings;
    }

    // Every agent at the counter sees all cars currently out, so any agent can record a return.
    public List<Rental> active(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            return rentals.active(null);
        });
    }

    // History stays personal: an agent sees the rentals they handed over or took back.
    public List<Rental> history(Long actor) {
        return inTransaction(() -> rentals.history(agentFilter(actor)));
    }

    private Long agentFilter(Long actor) {
        User user = Accounts.active(users, actor, "ADMIN", "AGENT");
        return Compte.from(user).isAdmin() ? null : actor;
    }

    public Rental forReturn(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            Rental rental = found(rentals.find(id, false), "La location");
            require("ACTIVE".equals(rental.getStatus()), "Cette location est déjà terminée.");
            return rental;
        });
    }

    public Long pickup(Long actor, Long reservationId, Integer mileage, BigDecimal fuel, String notes) {
        return inTransaction(() -> {
            User staff = Accounts.active(users, actor, "AGENT", "ADMIN");
            Long vehicleId = found(reservations.vehicleId(reservationId), "La réservation");
            Vehicle vehicle = found(vehicles.find(vehicleId, true), "Le véhicule");
            Reservation reservation = found(reservations.find(reservationId, true), "La réservation");
            require("CONFIRMED".equals(reservation.getStatus()), "Cette réservation n’est plus confirmée.");
            LocalDate today = LocalDate.now();
            require(!today.isBefore(reservation.getPickupDate()) && today.isBefore(reservation.getPlannedReturnDate()),
                    "La remise du véhicule doit avoir lieu pendant la période réservée.");
            require(vehicle.isActive() && "AVAILABLE".equals(vehicle.getStatus()) && !rentals.hasActiveRental(vehicleId),
                    "Ce véhicule n’est pas disponible.");
            require(mileage != null && mileage >= vehicle.getCurrentMileage(),
                    "Le kilométrage de départ doit être d’au moins " + vehicle.getCurrentMileage() + " km (compteur actuel du véhicule).");
            Rental rental = new Rental();
            rental.setReservation(reservation);
            rental.setCategorySnapshot(vehicle.getCategory());
            rental.setPickupAgent(staff);
            rental.setPickupAt(LocalDateTime.now().withNano(0));
            rental.setCreatedAt(rental.getPickupAt());
            rental.setPickupMileage(mileage);
            rental.setPickupFuelPct(money(fuel, "100", "Le niveau de carburant"));
            rental.setNotes(optional(notes, 4000, "Les remarques"));
            rental.setStatus("ACTIVE");
            reservation.setStatus("PICKED_UP");
            vehicle.setStatus("RENTED");
            vehicle.setCurrentMileage(mileage);
            vehicle.setUpdatedAt(rental.getPickupAt());
            rentals.save(rental);
            return rental.getId();
        });
    }

    public Long returnVehicle(Long actor, Long rentalId, LocalDateTime returnedAt, Integer mileage, BigDecimal fuel) {
        return inTransaction(() -> {
            User staff = Accounts.active(users, actor, "AGENT", "ADMIN");
            Long vehicleId = found(rentals.vehicleId(rentalId), "La location");
            Vehicle vehicle = found(vehicles.find(vehicleId, true), "Le véhicule");
            Rental rental = found(rentals.find(rentalId, true), "La location");
            require("ACTIVE".equals(rental.getStatus()), "Cette location est déjà terminée.");
            LocalDateTime now = LocalDateTime.now();
            require(returnedAt != null && !returnedAt.isBefore(rental.getPickupAt()) && !returnedAt.isAfter(now),
                    "La date de retour doit être comprise entre le départ réel et maintenant.");
            int minimum = Math.max(rental.getPickupMileage(), vehicle.getCurrentMileage());
            require(mileage != null && mileage >= minimum,
                    "Le kilométrage de retour doit être d’au moins " + minimum + " km (relevé au départ).");
            rental.setReturnMileage(mileage);
            rental.setReturnFuelPct(money(fuel, "100", "Le niveau de carburant"));
            rental.setReturnedAt(returnedAt);
            rental.setReturnAgent(staff);
            rental.setStatus("RETURNED");
            rental.getReservation().setStatus("COMPLETED");
            vehicle.setStatus("AVAILABLE");
            vehicle.setCurrentMileage(mileage);
            vehicle.setUpdatedAt(now);
            Invoice invoice = FactureMetierImpl.calculate(rental, found(settings.current(), "La configuration"), now);
            invoices.save(invoice);
            return invoice.getId();
        });
    }
}
