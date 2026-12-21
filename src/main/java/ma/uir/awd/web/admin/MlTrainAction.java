package ma.uir.awd.web.admin;

import ma.uir.awd.model.MlTrainingRun;
import ma.uir.awd.web.Services;

// Extends MlAction so that a refused request can show the ML page again with its message.
public class MlTrainAction extends MlAction {
    @Override
    protected String run() {
        if ("admin-ml-refresh".equals(route())) {
            Services.PREDICTIONS.refreshForecasts(actor());
            flash("Prévisions actualisées avec le modèle enregistré, sans réentraînement.");
            return "saved";
        }
        MlTrainingRun run = Services.PREDICTIONS.trainNextWeeks(actor());
        if ("SUCCEEDED".equals(run.getStatus())) {
            flash("Modèle entraîné et enregistré. Prévisions calculées à partir des locations historiques.");
        }
        return "saved";
    }

    @Override
    protected String onError() throws Exception {
        super.run();
        return INPUT;
    }
}
