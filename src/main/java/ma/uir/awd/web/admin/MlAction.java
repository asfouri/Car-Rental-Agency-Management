package ma.uir.awd.web.admin;

import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;
import ma.uir.awd.metier.IPredictionMetier;
import ma.uir.awd.model.MlForecast;
import ma.uir.awd.model.MlTrainingRun;
import java.util.List;

public class MlAction extends BaseAction {
    private List<MlTrainingRun> runs;
    private List<MlForecast> forecasts;

    public List<MlTrainingRun> getRuns() { return runs; }
    public List<MlForecast> getForecasts() { return forecasts; }
    public MlTrainingRun getLatestRun() { return runs == null || runs.isEmpty() ? null : runs.get(0); }
    public MlTrainingRun getSuccessfulRun() {
        return runs == null ? null : runs.stream().filter(run -> "SUCCEEDED".equals(run.getStatus())).findFirst().orElse(null);
    }

    @Override
    protected String run() {
        IPredictionMetier.DashboardData data = Services.PREDICTIONS.dashboard(actor());
        runs = data.runs();
        forecasts = data.forecasts();
        return SUCCESS;
    }
}
