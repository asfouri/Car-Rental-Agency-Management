package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import static ma.uir.awd.metier.Validation.*;

public class VehiculeMetierImpl extends TransactionalMetier implements IVehiculeMetier {
    private final IVehiculeDao vehicles;
    private final ICategorieDao categories;
    private final IUserDao users;
    private final IReservationDao reservations;
    private final ILocationDao rentals;

    public VehiculeMetierImpl(ITransactionDao transactions, IVehiculeDao vehicles, ICategorieDao categories,
                              IUserDao users, IReservationDao reservations, ILocationDao rentals) {
        super(transactions);
        this.vehicles = vehicles;
        this.categories = categories;
        this.users = users;
        this.reservations = reservations;
        this.rentals = rentals;
    }

    public List<Vehicle> search(Search filter) {
        if (filter.start() != null || filter.end() != null) dates(filter.start(), filter.end());
        if (filter.min() != null) money(filter.min(), "99999999.99", "Le prix minimum");
        if (filter.max() != null) money(filter.max(), "99999999.99", "Le prix maximum");
        require(filter.min() == null || filter.max() == null || filter.min().compareTo(filter.max()) <= 0,
                "Le prix maximum doit être supérieur ou égal au minimum.");
        if (filter.fuel() != null) fuel(filter.fuel());
        if (filter.gearbox() != null) gearbox(filter.gearbox());
        return inTransaction(() -> {
            List<Vehicle> candidates = vehicles.catalog(filter.category(), filter.fuel(), filter.gearbox(),
                    filter.min(), filter.max());
            if (filter.start() == null) return onePerModel(candidates);
            LocalDate today = LocalDate.now();
            require(!filter.start().isBefore(today), "Choisissez une date de départ à partir d’aujourd’hui.");
            var unavailable = reservations.overlapping(filter.start(), filter.end());
            unavailable.addAll(rentals.overdueVehicles(today));
            List<Vehicle> available = candidates.stream().filter(v -> !"MAINTENANCE".equals(v.getStatus()))
                    .filter(v -> !unavailable.contains(v.getId())).toList();
            return onePerModel(available);
        });
    }

    // One card per model. Without dates the card may be booked on the dates the customer picks later;
    // freeSameModel then points to an identical free copy. Prefer a bookable copy: available, then rented.
    private static List<Vehicle> onePerModel(List<Vehicle> candidates) {
        Map<String, Vehicle> unique = new LinkedHashMap<>();
        Comparator<Vehicle> preferredCopy = Comparator
                .comparingInt((Vehicle v) -> switch (v.getStatus()) {
                    case "AVAILABLE" -> 0;
                    case "RENTED" -> 1;
                    default -> 2;
                })
                .thenComparing(Vehicle::getDailyRate);
        for (Vehicle candidate : candidates) {
            unique.merge(candidate.getName(), candidate,
                    (current, next) -> preferredCopy.compare(next, current) < 0 ? next : current);
        }
        return List.copyOf(unique.values());
    }

    static String fuel(String value) {
        return choice(value, "Le carburant", "PETROL", "DIESEL", "HYBRID", "ELECTRIC", "OTHER");
    }

    static String gearbox(String value) {
        return choice(value, "La boîte de vitesses", "MANUAL", "AUTOMATIC");
    }

    public Vehicle publicVehicle(Long id) {
        return inTransaction(() -> {
            Vehicle vehicle = found(vehicles.find(id, false), "Le véhicule");
            require(vehicle.isActive() && vehicle.getCategory().isActive(), "Le véhicule est indisponible.");
            return vehicle;
        });
    }

    // When the chosen car is taken for the requested dates, suggest the cheapest identical copy that is free.
    // The refusal itself is unchanged: a car that is booked, rented or in maintenance is never booked twice.
    // Returns null when the chosen car is free (the booking failed for another reason) or no copy is free.
    public Vehicle freeSameModel(Long id, LocalDate start, LocalDate end) {
        dates(start, end);
        LocalDate today = LocalDate.now();
        require(!start.isBefore(today), "Choisissez une date de départ à partir d’aujourd’hui.");
        return inTransaction(() -> {
            var unavailable = reservations.overlapping(start, end);
            unavailable.addAll(rentals.overdueVehicles(today));
            Vehicle chosen = found(vehicles.find(id, false), "Le véhicule");
            boolean chosenTaken = unavailable.contains(id) || "MAINTENANCE".equals(chosen.getStatus());
            if (!chosenTaken) return null;
            return vehicles.sameModel(id).stream()
                    .filter(v -> v.getCategory().isActive() && !"MAINTENANCE".equals(v.getStatus()))
                    .filter(v -> !unavailable.contains(v.getId()))
                    .findFirst().orElse(null);
        });
    }

    public List<Vehicle> fleet(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            return vehicles.fleet();
        });
    }

    public Vehicle get(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            return found(vehicles.find(id, false), "Le véhicule");
        });
    }

    public void save(Long actor, Long id, Details input) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            Vehicle vehicle = id == null ? new Vehicle() : found(vehicles.find(id, true), "Le véhicule");
            require(vehicle.isActive(), "Ce véhicule est archivé.");
            VehicleCategory category = found(categories.find(input.category()), "La catégorie");
            require(category.isActive(), "Cette catégorie est inactive.");
            vehicle.setCategory(category);
            vehicle.setBrand(required(input.brand(), 80, "La marque"));
            vehicle.setModel(required(input.model(), 100, "Le modèle"));
            vehicle.setLicencePlate(required(input.plate(), 30, "La plaque").toUpperCase(Locale.ROOT));
            vehicle.setFuelType(fuel(input.fuel()));
            vehicle.setGearbox(gearbox(input.gearbox()));
            require(input.seats() != null && input.seats() >= 1 && input.seats() <= 30, "Le nombre de places est invalide.");
            require(input.mileage() != null && input.mileage() >= vehicle.getCurrentMileage(), "Le kilométrage ne peut pas diminuer.");
            vehicle.setSeats(input.seats().shortValue());
            vehicle.setCurrentMileage(input.mileage());
            vehicle.setDailyRate(money(input.rate(), "99999999.99", "Le tarif journalier"));
            if (input.photo() != null) vehicle.setPhotoUrl(input.photo());
            if ("RENTED".equals(vehicle.getStatus())) {
                require(!input.maintenance(), "Un véhicule loué ne peut pas passer en maintenance.");
            } else {
                // Booked customers must not be left with a car that cannot be picked up.
                if (input.maintenance() && id != null && !"MAINTENANCE".equals(vehicle.getStatus())) {
                    require(!reservations.hasConfirmedBookings(id, LocalDate.now()),
                            "Ce véhicule a des réservations confirmées à venir : annulez-les avant de le passer en maintenance.");
                }
                vehicle.setStatus(input.maintenance() ? "MAINTENANCE" : "AVAILABLE");
            }
            vehicle.setUpdatedAt(LocalDateTime.now());
            if (id == null) {
                vehicle.setCreatedAt(vehicle.getUpdatedAt());
                vehicles.save(vehicle);
            }
            return null;
        });
    }

    public void delete(Long actor, Long id) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN", "AGENT");
            Vehicle vehicle = found(vehicles.find(id, true), "Le véhicule");
            require(!rentals.hasActiveRental(id) && !reservations.hasConfirmedBookings(id, LocalDate.now()),
                    "Ce véhicule a des réservations ou une location en cours.");
            vehicle.setActive(false);
            vehicle.setUpdatedAt(LocalDateTime.now());
            return null;
        });
    }
}
