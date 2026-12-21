package ma.uir.awd.metier;

import ma.uir.awd.model.MlForecast;
import ma.uir.awd.model.MlTrainingRun;
import java.util.List;

public interface IPredictionMetier {
    record DashboardData(List<MlTrainingRun> runs, List<MlForecast> forecasts) {}

    DashboardData dashboard(Long actor);
    MlTrainingRun trainNextWeeks(Long actor);
    MlTrainingRun refreshForecasts(Long actor);
}
