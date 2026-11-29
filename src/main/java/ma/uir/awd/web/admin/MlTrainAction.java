package ma.uir.awd.web.admin;

import ma.uir.awd.model.MlTrainingRun;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;

public class MlTrainAction extends BaseAction {
    private MlTrainingRun run;

    public MlTrainingRun getRun() { return run; }

    @Override
    protected String run() {
        run = Services.PREDICTIONS.trainNextWeeks(actor());
        if ("SUCCEEDED".equals(run.getStatus())) {
            flash("Prévisions calculées avec succès à partir des locations historiques.");
        }
        return "saved";
    }
}
