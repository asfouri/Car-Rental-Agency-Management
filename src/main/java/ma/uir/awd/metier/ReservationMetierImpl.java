package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashSet;
import java.util.List;

import static ma.uir.awd.metier.Validation.*;

public class ReservationMetierImpl extends TransactionalMetier implements IReservationMetier {
    // Agency limits: a booking lasts at most 30 days and starts at most one year ahead.
    static final int MAX_RENTAL_DAYS = 30;
    static final int MAX_ADVANCE_DAYS = 365;

    private final IReservationDao reservations;
    private final IVehiculeDao vehicles;
    private final IEquipementDao equipment;
    private final ILocationDao rentals;
    private final IUserDao users;

    public ReservationMetierImpl(ITransactionDao transactions, IReservationDao reservations, IVehiculeDao vehicles,
                                 IEquipementDao equipment, ILocationDao rentals, IUserDao users) {
        super(transactions);
        this.reservations = reservations;
        this.vehicles = vehicles;
        this.equipment = equipment;
        this.rentals = rentals;
        this.users = users;
    }

    public List<Reservation> mine(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "CUSTOMER");
            return reservations.byCustomer(actor);
        });
    }

    public List<Reservation> confirmed(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "AGENT", "ADMIN");
            return reservations.confirmed();
        });
    }

    public Reservation forPickup(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "AGENT", "ADMIN");
            Reservation reservation = found(reservations.find(id, false), "La réservation");
            require("CONFIRMED".equals(reservation.getStatus()), "Cette réservation n’est plus confirmée.");
            require(LocalDate.now().isBefore(reservation.getPlannedReturnDate()),
                    "La période de cette réservation est terminée : annulez-la comme non présentée.");
            return reservation;
        });
    }

    public Long book(Long actor, Long vehicleId, LocalDate start, LocalDate end, List<Long> equipmentIds) {
        dates(start, end);
        LocalDate today = LocalDate.now();
        require(!start.isBefore(today), "Choisissez une date de départ à partir d’aujourd’hui.");
        require(ChronoUnit.DAYS.between(start, end) <= MAX_RENTAL_DAYS,
                "La durée de location ne peut pas dépasser " + MAX_RENTAL_DAYS + " jours.");
        require(!start.isAfter(today.plusDays(MAX_ADVANCE_DAYS)),
                "Les réservations sont ouvertes jusqu’à " + MAX_ADVANCE_DAYS + " jours à l’avance.");
        return inTransaction(() -> {
            User customer = Accounts.active(users, actor, "CUSTOMER");
            Vehicle vehicle = found(vehicles.find(vehicleId, true), "Le véhicule");
            require(vehicle.isActive() && vehicle.getCategory().isActive() && !"MAINTENANCE".equals(vehicle.getStatus()),
                    "Ce véhicule n’est pas réservable.");
            require(!reservations.overlaps(vehicleId, start, end)
                    && !rentals.overdueVehicles(today).contains(vehicleId),
                    "Ce véhicule est déjà réservé ou loué sur la période demandée.");
            Reservation reservation = new Reservation();
            reservation.setVehicle(vehicle);
            reservation.setCustomer(customer);
            reservation.setPickupDate(start);
            reservation.setPlannedReturnDate(end);
            reservation.setVehicleDailyRate(vehicle.getDailyRate());
            reservation.setStatus("CONFIRMED");
            reservation.setCreatedAt(LocalDateTime.now());
            for (Long id : new LinkedHashSet<>(equipmentIds)) {
                Equipment item = found(equipment.find(id), "L’équipement");
                require(item.isActive(), "Un équipement sélectionné n’est plus disponible.");
                reservation.getEquipmentLines().add(new ReservationEquipment(reservation, item));
            }
            reservations.save(reservation);
            return reservation.getId();
        });
    }

    public void cancel(Long actor, Long id) {
        inTransaction(() -> {
            Accounts.active(users, actor, "CUSTOMER");
            Reservation reservation = found(reservations.find(id, true), "La réservation");
            authorize(actor.equals(reservation.getCustomer().getId()));
            require("CONFIRMED".equals(reservation.getStatus()), "Seule une réservation confirmée peut être annulée.");
            reservation.setStatus("CANCELLED");
            reservation.setCancelledAt(LocalDateTime.now());
            return null;
        });
    }

    // Counter staff cancel a confirmed booking: a no-show once the pick-up day has passed,
    // or on the customer's request before it. The reason is set here, not typed by the agent.
    public void cancelByAgency(Long actor, Long id) {
        inTransaction(() -> {
            Accounts.active(users, actor, "AGENT", "ADMIN");
            Reservation reservation = found(reservations.find(id, true), "La réservation");
            require("CONFIRMED".equals(reservation.getStatus()), "Seule une réservation confirmée peut être annulée.");
            boolean noShow = LocalDate.now().isAfter(reservation.getPickupDate());
            reservation.setStatus("CANCELLED");
            reservation.setCancelledAt(LocalDateTime.now());
            reservation.setCancellationReason(noShow ? "Client non présenté" : "Annulée par l’agence");
            return null;
        });
    }
}
