package ma.uir.awd.dao;

import ma.uir.awd.model.MlForecast;
import ma.uir.awd.model.MlTrainingRun;
import ma.uir.awd.model.VehicleCategory;
import java.time.LocalDateTime;
import java.util.List;

public interface IMlDao {
    record RentalEvent(Long categoryId, LocalDateTime pickupAt) {}

    List<VehicleCategory> categories();
    List<RentalEvent> rentalEventsBefore(LocalDateTime exclusiveEnd);
    List<MlTrainingRun> recentRuns(int limit);
    List<MlForecast> forecastsForRun(Long runId);
    MlTrainingRun latestSucceededRun();
    void deleteForecasts(Long runId);
    void createRun(MlTrainingRun run);
    void updateRun(MlTrainingRun run);
    void saveForecast(Long runId, Long categoryId, java.time.LocalDate weekStart,
                      java.math.BigDecimal predictedRentals);
}
