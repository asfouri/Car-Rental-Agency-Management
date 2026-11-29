package ma.uir.awd.metier;

import ma.uir.awd.dao.ILocationDao;
import ma.uir.awd.dao.IReservationDao;
import ma.uir.awd.dao.ITransactionDao;
import ma.uir.awd.dao.IUserDao;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.model.Vehicle;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

public class RecommendationMetierImpl extends TransactionalMetier implements IRecommendationMetier {
    private static final Set<String> USEFUL_STATUSES = Set.of("CONFIRMED", "PICKED_UP", "COMPLETED");
    private final IVehiculeMetier vehicles;
    private final IReservationDao reservations;
    private final ILocationDao rentals;
    private final IUserDao users;

    public RecommendationMetierImpl(ITransactionDao transactions, IVehiculeMetier vehicles,
                                    IReservationDao reservations, ILocationDao rentals, IUserDao users) {
        super(transactions);
        this.vehicles = vehicles;
        this.reservations = reservations;
        this.rentals = rentals;
        this.users = users;
    }

    @Override
    public Selection forCustomer(Long actor, IVehiculeMetier.Search filter, int limit) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "CUSTOMER");
            List<Reservation> history = reservations.byCustomer(actor).stream()
                    .filter(reservation -> USEFUL_STATUSES.contains(reservation.getStatus())).toList();
            if (history.isEmpty()) return popularInTransaction(filter, limit);

            Preferences preferences = Preferences.from(history);
            List<Vehicle> candidates = availableCandidates(filter);
            Map<Long, Long> popularity = popularityMap();
            List<Vehicle> ranked = candidates.stream().sorted(Comparator
                    .comparingDouble((Vehicle vehicle) -> preferences.score(vehicle)).reversed()
                    .thenComparing(Comparator.comparingLong(
                            (Vehicle vehicle) -> popularity.getOrDefault(vehicle.getId(), 0L)).reversed())
                    .thenComparing(Vehicle::getDailyRate)
                    .thenComparing(Vehicle::getName)).limit(safeLimit(limit)).toList();
            return new Selection(ranked, true, false);
        });
    }

    @Override
    public Selection popular(IVehiculeMetier.Search filter, int limit) {
        return inTransaction(() -> popularInTransaction(filter, limit));
    }

    private Selection popularInTransaction(IVehiculeMetier.Search filter, int limit) {
        List<Vehicle> candidates = availableCandidates(filter);
        Map<Long, Long> popularity = popularityMap();
        boolean hasPopularity = !popularity.isEmpty();
        List<Vehicle> ranked = candidates.stream().sorted(Comparator
                .comparingLong((Vehicle vehicle) -> popularity.getOrDefault(vehicle.getId(), 0L)).reversed()
                .thenComparing(Vehicle::getDailyRate)
                .thenComparing(Vehicle::getName)).limit(safeLimit(limit)).toList();
        return new Selection(ranked, false, hasPopularity);
    }

    private List<Vehicle> availableCandidates(IVehiculeMetier.Search filter) {
        return vehicles.search(filter).stream()
                .filter(vehicle -> filter.start() != null || "AVAILABLE".equals(vehicle.getStatus()))
                .toList();
    }

    private Map<Long, Long> popularityMap() {
        return rentals.vehiclePopularity().stream().collect(Collectors.toMap(
                ILocationDao.VehiclePopularity::vehicleId, ILocationDao.VehiclePopularity::rentalCount));
    }

    private static int safeLimit(int limit) { return Math.max(0, Math.min(limit, 12)); }

    private record Preferences(Map<Long, Integer> categories, Map<String, Integer> fuels,
                               Map<String, Integer> gearboxes, BigDecimal averageRate, int total) {
        private static Preferences from(List<Reservation> history) {
            Map<Long, Integer> categories = new HashMap<>();
            Map<String, Integer> fuels = new HashMap<>();
            Map<String, Integer> gearboxes = new HashMap<>();
            BigDecimal rateTotal = BigDecimal.ZERO;
            for (Reservation reservation : history) {
                Vehicle previous = reservation.getVehicle();
                categories.merge(previous.getCategory().getId(), 1, Integer::sum);
                fuels.merge(previous.getFuelType(), 1, Integer::sum);
                gearboxes.merge(previous.getGearbox(), 1, Integer::sum);
                rateTotal = rateTotal.add(reservation.getVehicleDailyRate());
            }
            BigDecimal averageRate = rateTotal.divide(BigDecimal.valueOf(history.size()), 2, RoundingMode.HALF_UP);
            return new Preferences(categories, fuels, gearboxes, averageRate, history.size());
        }

        private double score(Vehicle candidate) {
            double category = 6.0 * categories.getOrDefault(candidate.getCategory().getId(), 0) / total;
            double fuel = 2.5 * fuels.getOrDefault(candidate.getFuelType(), 0) / total;
            double gearbox = 1.5 * gearboxes.getOrDefault(candidate.getGearbox(), 0) / total;
            double priceDifference = candidate.getDailyRate().subtract(averageRate).abs().doubleValue()
                    / Math.max(averageRate.doubleValue(), 1.0);
            double price = Math.max(0, 2.0 * (1.0 - priceDifference));
            return category + fuel + gearbox + price;
        }
    }
}
