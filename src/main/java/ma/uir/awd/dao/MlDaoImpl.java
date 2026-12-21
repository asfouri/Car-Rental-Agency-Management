package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import static ma.uir.awd.dao.HibernateUtil.session;

public class MlDaoImpl implements IMlDao {
    @Override
    public List<VehicleCategory> categories() {
        return session().createQuery("from VehicleCategory where active = true order by name", VehicleCategory.class)
                .list();
    }

    @Override
    public List<RentalEvent> rentalEventsBefore(LocalDateTime exclusiveEnd) {
        return session().createQuery("""
                select r.categorySnapshot.id, r.pickupAt from Rental r
                where r.pickupAt < :end order by r.pickupAt
                """, Object[].class).setParameter("end", exclusiveEnd).list().stream()
                .map(row -> new RentalEvent((Long) row[0], (LocalDateTime) row[1])).toList();
    }

    @Override
    public List<MlTrainingRun> recentRuns(int limit) {
        return session().createQuery("from MlTrainingRun order by startedAt desc, id desc", MlTrainingRun.class)
                .setMaxResults(limit).list();
    }

    @Override
    public List<MlForecast> forecastsForRun(Long runId) {
        return session().createQuery("""
                select f from MlForecast f join fetch f.category
                where f.trainingRun.id = :run order by f.weekStart, f.category.name
                """, MlForecast.class).setParameter("run", runId).list();
    }

    @Override
    public MlTrainingRun latestSucceededRun() {
        return session().createQuery("""
                from MlTrainingRun where status = 'SUCCEEDED' order by startedAt desc, id desc
                """, MlTrainingRun.class).setMaxResults(1).uniqueResult();
    }

    @Override
    public void deleteForecasts(Long runId) {
        session().createQuery("delete from MlForecast where trainingRun.id = :run")
                .setParameter("run", runId).executeUpdate();
    }

    @Override
    public void createRun(MlTrainingRun run) { session().persist(run); }

    @Override
    public void updateRun(MlTrainingRun run) {
        MlTrainingRun managed = session().find(MlTrainingRun.class, run.getId());
        if (managed == null) throw new IllegalStateException("L’exécution ML à mettre à jour est introuvable.");
        managed.setStatus(run.getStatus());
        managed.setTrainSamples(run.getTrainSamples());
        managed.setTestSamples(run.getTestSamples());
        managed.setMae(run.getMae());
        managed.setRmse(run.getRmse());
        managed.setBaselineMae(run.getBaselineMae());
        managed.setBaselineRmse(run.getBaselineRmse());
        managed.setFinishedAt(run.getFinishedAt());
        managed.setErrorMessage(run.getErrorMessage());
        managed.setModelFilePath(run.getModelFilePath());
    }

    @Override
    public void saveForecast(Long runId, Long categoryId, LocalDate weekStart, BigDecimal predictedRentals) {
        MlForecast forecast = new MlForecast();
        forecast.setTrainingRun(session().getReference(MlTrainingRun.class, runId));
        forecast.setCategory(session().getReference(VehicleCategory.class, categoryId));
        forecast.setWeekStart(weekStart);
        forecast.setPredictedRentals(predictedRentals);
        session().persist(forecast);
    }
}
