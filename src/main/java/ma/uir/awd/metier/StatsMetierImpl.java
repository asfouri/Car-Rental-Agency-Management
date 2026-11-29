package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.TextStyle;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;

import static ma.uir.awd.metier.Validation.*;

public class StatsMetierImpl extends TransactionalMetier implements IStatsMetier {
    private final IFactureDao invoices;
    private final ILocationDao rentals;
    private final IVehiculeDao vehicles;
    private final IReservationDao reservations;
    private final IUserDao users;
    private final IParametreDao settings;

    public StatsMetierImpl(ITransactionDao transactions, IFactureDao invoices, ILocationDao rentals,
                           IVehiculeDao vehicles, IReservationDao reservations, IUserDao users, IParametreDao settings) {
        super(transactions);
        this.invoices = invoices;
        this.rentals = rentals;
        this.vehicles = vehicles;
        this.reservations = reservations;
        this.users = users;
        this.settings = settings;
    }

    public Report report(Long actor, int year) {
        require(year >= 1000 && year <= 9998, "Année invalide.");
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            LocalDate today = LocalDate.now();
            LocalDateTime yearStart = LocalDate.of(year, 1, 1).atStartOfDay();
            LocalDateTime monthStart = today.withDayOfMonth(1).atStartOfDay();
            List<Invoice> period = invoices.forPeriod(yearStart, yearStart.plusYears(1));
            BigDecimal monthRevenue = invoices.forPeriod(monthStart, monthStart.plusMonths(1)).stream()
                    .map(Invoice::getTotalAmount).reduce(BigDecimal.ZERO, BigDecimal::add);
            Map<String, BigDecimal> months = new LinkedHashMap<>();
            for (int month = 1; month <= 12; month++) {
                months.put(Month.of(month).getDisplayName(TextStyle.SHORT, Locale.FRENCH), BigDecimal.ZERO);
            }
            Map<String, BigDecimal> categories = new TreeMap<>();
            for (Invoice invoice : period) {
                String month = invoice.getIssuedAt().getMonth().getDisplayName(TextStyle.SHORT, Locale.FRENCH);
                months.merge(month, invoice.getTotalAmount(), BigDecimal::add);
                categories.merge(invoice.getRental().getCategorySnapshot().getName(), invoice.getTotalAmount(), BigDecimal::add);
            }
            List<Rental> active = rentals.active(null);
            long late = active.stream().filter(r -> today.isAfter(r.getReservation().getPlannedReturnDate())).count();
            List<Vehicle> fleet = vehicles.fleet();
            int fleetSize = fleet.size();
            long available = fleet.stream().filter(v -> "AVAILABLE".equals(v.getStatus())).count();
            long maintenance = fleet.stream().filter(v -> "MAINTENANCE".equals(v.getStatus())).count();
            long upcomingPickups = reservations.confirmed().stream()
                    .filter(r -> !r.getPickupDate().isBefore(today)).count();
            long occupancy = fleetSize == 0 ? 0 : Math.round(active.size() * 100.0 / fleetSize);
            return new Report(year, monthRevenue, active.size(), late, occupancy, fleetSize, available, maintenance,
                    upcomingPickups,
                    found(settings.current(), "La configuration").getCurrencyCode(), months, categories);
        });
    }
}
