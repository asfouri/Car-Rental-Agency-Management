package ma.uir.awd.metier;

import ma.uir.awd.model.*;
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

public interface IStatsMetier {
    record Report(int year, BigDecimal monthRevenue, long activeRentals, long lateRentals,
                  long occupancy, long fleetSize, long availableVehicles, long maintenanceVehicles,
                  long upcomingPickups, String currency, Map<String, BigDecimal> months,
                  Map<String, BigDecimal> categories) {
        public int getYear() { return year; }
        public BigDecimal getMonthRevenue() { return monthRevenue; }
        public long getActiveRentals() { return activeRentals; }
        public long getLateRentals() { return lateRentals; }
        public long getOccupancy() { return occupancy; }
        public long getFleetSize() { return fleetSize; }
        public long getAvailableVehicles() { return availableVehicles; }
        public long getMaintenanceVehicles() { return maintenanceVehicles; }
        public long getUpcomingPickups() { return upcomingPickups; }
        public String getCurrency() { return currency; }
        public Map<String, BigDecimal> getMonths() { return months; }
        public Map<String, BigDecimal> getCategories() { return categories; }
    }
    Report report(Long actor, int year);
}
