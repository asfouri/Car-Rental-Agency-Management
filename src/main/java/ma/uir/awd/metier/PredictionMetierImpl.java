package ma.uir.awd.metier;

import ma.uir.awd.dao.IMlDao;
import ma.uir.awd.dao.ITransactionDao;
import ma.uir.awd.dao.IUserDao;
import ma.uir.awd.model.MlForecast;
import ma.uir.awd.model.MlTrainingRun;
import ma.uir.awd.model.User;
import ma.uir.awd.model.VehicleCategory;
import weka.classifiers.functions.LinearRegression;
import weka.core.Attribute;
import weka.core.DenseInstance;
import weka.core.Instance;
import weka.core.Instances;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.time.temporal.WeekFields;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.logging.Level;
import java.util.logging.Logger;

public class PredictionMetierImpl implements IPredictionMetier {
    private static final Logger LOG = Logger.getLogger(PredictionMetierImpl.class.getName());
    private static final int FORECAST_WEEKS = 4;
    private static final int VALIDATION_WEEKS = 12;
    private static final int MIN_HISTORY_WEEKS = 16;
    private static final int RECENT_RUNS = 8;
    private static final String ALGORITHM = "Weka LinearRegression (tendance, saison et retards)";
    private static final String BASELINE = "S-52 / moyenne mobile 4 semaines";

    private final ITransactionDao transactions;
    private final IMlDao ml;
    private final IUserDao users;

    public PredictionMetierImpl(ITransactionDao transactions, IMlDao ml, IUserDao users) {
        this.transactions = transactions;
        this.ml = ml;
        this.users = users;
    }

    @Override
    public DashboardData dashboard(Long actor) {
        return transactions.inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            List<MlTrainingRun> runs = ml.recentRuns(RECENT_RUNS);
            MlTrainingRun latestSuccessful = runs.stream()
                    .filter(run -> "SUCCEEDED".equals(run.getStatus())).findFirst().orElse(null);
            List<MlForecast> forecasts = latestSuccessful != null
                    ? ml.forecastsForRun(latestSuccessful.getId()) : List.of();
            return new DashboardData(runs, forecasts);
        });
    }

    @Override
    public MlTrainingRun trainNextWeeks(Long actor) {
        LocalDate today = LocalDate.now();
        LocalDate currentWeek = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        LocalDate lastCompleteWeek = currentWeek.minusWeeks(1);
        TrainingInput input = transactions.inTransaction(() -> {
            User admin = Accounts.active(users, actor, "ADMIN");
            MlTrainingRun run = new MlTrainingRun();
            run.setAlgorithm(ALGORITHM);
            run.setBaselineAlgorithm(BASELINE);
            run.setStatus("TRAINING");
            run.setStartedAt(LocalDateTime.now());
            run.setTriggeredBy(admin);
            ml.createRun(run);
            return new TrainingInput(run, ml.categories(), ml.rentalEventsBefore(currentWeek.atStartOfDay()),
                    lastCompleteWeek);
        });

        try {
            TrainingResult result = train(input);
            MlTrainingRun run = input.run();
            run.setTrainSamples(result.trainSamples());
            run.setTestSamples(result.testSamples());
            run.setMae(metric(result.mae()));
            run.setRmse(metric(result.rmse()));
            run.setBaselineMae(metric(result.baselineMae()));
            run.setBaselineRmse(metric(result.baselineRmse()));
            run.setStatus("SUCCEEDED");
            run.setFinishedAt(LocalDateTime.now());
            run.setErrorMessage(null);
            transactions.inTransaction(() -> {
                Accounts.active(users, actor, "ADMIN");
                ml.updateRun(run);
                for (ForecastPoint point : result.forecasts()) {
                    ml.saveForecast(run.getId(), point.categoryId(), point.weekStart(), point.predictedRentals());
                }
                return null;
            });
            return run;
        } catch (Exception failure) {
            LOG.log(Level.SEVERE, "AutoLoc weekly demand model training failed", failure);
            MlTrainingRun run = input.run();
            run.setStatus("FAILED");
            run.setFinishedAt(LocalDateTime.now());
            run.setErrorMessage(failure instanceof BusinessException
                    ? failure.getMessage() : "Erreur technique pendant l’entraînement.");
            try {
                transactions.inTransaction(() -> {
                    Accounts.active(users, actor, "ADMIN");
                    ml.updateRun(run);
                    return null;
                });
            } catch (RuntimeException persistFailure) {
                LOG.log(Level.SEVERE, "Could not mark ML training run as failed", persistFailure);
            }
            return run;
        }
    }

    private TrainingResult train(TrainingInput input) throws Exception {
        if (input.categories().isEmpty()) throw new BusinessException("Aucune catégorie active à prévoir.");
        if (input.events().isEmpty()) throw new BusinessException("Aucune location historique n’est disponible pour entraîner le modèle.");

        LocalDate firstWeek = input.events().stream().map(event -> weekStart(event.pickupAt().toLocalDate()))
                .min(LocalDate::compareTo).orElseThrow();
        long numberOfWeeks = ChronoUnit.WEEKS.between(firstWeek, input.lastCompleteWeek()) + 1;
        if (numberOfWeeks < MIN_HISTORY_WEEKS) {
            throw new BusinessException("Historique insuffisant : il faut au moins 16 semaines de locations.");
        }
        if (numberOfWeeks > 520) {
            firstWeek = input.lastCompleteWeek().minusWeeks(519);
            numberOfWeeks = 520;
        }

        Map<Long, Map<LocalDate, Double>> counts = new HashMap<>();
        for (IMlDao.RentalEvent event : input.events()) {
            LocalDate week = weekStart(event.pickupAt().toLocalDate());
            if (!week.isBefore(firstWeek) && !week.isAfter(input.lastCompleteWeek())) {
                counts.computeIfAbsent(event.categoryId(), ignored -> new HashMap<>())
                        .merge(week, 1.0, Double::sum);
            }
        }

        List<ForecastPoint> forecasts = new ArrayList<>();
        MetricTotals totals = new MetricTotals();
        for (VehicleCategory category : input.categories()) {
            List<Double> series = new ArrayList<>();
            for (long week = 0; week < numberOfWeeks; week++) {
                LocalDate date = firstWeek.plusWeeks(week);
                series.add(counts.getOrDefault(category.getId(), Map.of()).getOrDefault(date, 0.0));
            }
            boolean annualLag = series.size() >= 72;
            int firstUsable = annualLag ? 52 : 4;
            int validationSize = Math.min(VALIDATION_WEEKS, Math.max(1, (series.size() - firstUsable) / 5));
            int trainEnd = series.size() - validationSize;
            if (trainEnd - firstUsable < 8) {
                throw new BusinessException("Historique insuffisant pour la catégorie « " + category.getName() + " ».");
            }

            Instances training = newDataset(category.getName(), series.size() - firstUsable, annualLag);
            addTrainingRows(training, series, firstWeek, firstUsable, trainEnd, annualLag);
            LinearRegression validationModel = new LinearRegression();
            validationModel.buildClassifier(training);
            totals.trainSamples += training.numInstances();

            for (int index = trainEnd; index < series.size(); index++) {
                double estimate = Math.max(0, validationModel.classifyInstance(instance(
                        training, features(index, firstWeek, series, annualLag))));
                double actual = series.get(index);
                double baseline = baseline(series, index);
                totals.add(estimate, actual, baseline);
            }

            Instances fullTraining = newDataset(category.getName(), series.size() - firstUsable, annualLag);
            addTrainingRows(fullTraining, series, firstWeek, firstUsable, series.size(), annualLag);
            LinearRegression finalModel = new LinearRegression();
            finalModel.buildClassifier(fullTraining);
            List<Double> projected = new ArrayList<>(series);
            LocalDate currentWeek = input.lastCompleteWeek().plusWeeks(1);
            for (int offset = 0; offset <= FORECAST_WEEKS; offset++) {
                LocalDate target = currentWeek.plusWeeks(offset);
                int index = projected.size();
                double prediction = Math.max(0, finalModel.classifyInstance(
                        instance(fullTraining, features(index, firstWeek, projected, annualLag))));
                prediction = Math.rint(prediction * 100.0) / 100.0;
                projected.add(prediction);
                if (offset > 0) {
                    forecasts.add(new ForecastPoint(category.getId(), target,
                            BigDecimal.valueOf(prediction).setScale(2, RoundingMode.HALF_UP)));
                }
            }
        }

        if (totals.samples == 0) throw new BusinessException("Le modèle n’a pas pu être évalué sur les semaines historiques.");
        return new TrainingResult(forecasts, totals.trainSamples, totals.samples,
                totals.mae(), totals.rmse(), totals.baselineMae(), totals.baselineRmse());
    }

    private static Instances newDataset(String name, int capacity, boolean annualLag) {
        ArrayList<Attribute> attributes = new ArrayList<>(List.of(
                new Attribute("trend_week"), new Attribute("season_sin"), new Attribute("season_cos"),
                new Attribute("lag_1"), new Attribute("lag_4")));
        if (annualLag) attributes.add(new Attribute("lag_52"));
        attributes.add(new Attribute("rentals"));
        Instances data = new Instances("demand_" + name.replaceAll("[^A-Za-z0-9]", "_"), attributes, capacity);
        data.setClassIndex(data.numAttributes() - 1);
        return data;
    }

    private static void addTrainingRows(Instances data, List<Double> series, LocalDate firstWeek,
                                        int start, int end, boolean annualLag) {
        for (int index = start; index < end; index++) {
            double[] values = Arrays.copyOf(features(index, firstWeek, series, annualLag), data.numAttributes());
            values[values.length - 1] = series.get(index);
            data.add(new DenseInstance(1.0, values));
        }
    }

    private static Instance instance(Instances dataset, double[] features) {
        double[] values = Arrays.copyOf(features, dataset.numAttributes());
        values[values.length - 1] = Double.NaN;
        DenseInstance instance = new DenseInstance(1.0, values);
        instance.setDataset(dataset);
        return instance;
    }

    private static double[] features(int index, LocalDate firstWeek, List<Double> series, boolean annualLag) {
        LocalDate date = firstWeek.plusWeeks(index);
        double weekOfYear = date.get(WeekFields.ISO.weekOfWeekBasedYear());
        double angle = 2 * Math.PI * weekOfYear / 52.1775;
        double[] features = new double[annualLag ? 6 : 5];
        features[0] = index;
        features[1] = Math.sin(angle);
        features[2] = Math.cos(angle);
        features[3] = series.get(index - 1);
        features[4] = series.get(index - 4);
        if (annualLag) features[5] = series.get(index - 52);
        return features;
    }

    private static double baseline(List<Double> series, int index) {
        if (index >= 52) return series.get(index - 52);
        int start = Math.max(0, index - 4);
        return series.subList(start, index).stream().mapToDouble(Double::doubleValue).average().orElse(0);
    }

    private static LocalDate weekStart(LocalDate date) {
        return date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }

    private static BigDecimal metric(double value) {
        return BigDecimal.valueOf(value).setScale(4, RoundingMode.HALF_UP);
    }

    private record TrainingInput(MlTrainingRun run, List<VehicleCategory> categories,
                                 List<IMlDao.RentalEvent> events, LocalDate lastCompleteWeek) {}
    private record ForecastPoint(Long categoryId, LocalDate weekStart, BigDecimal predictedRentals) {}
    private record TrainingResult(List<ForecastPoint> forecasts, int trainSamples, int testSamples,
                                  double mae, double rmse, double baselineMae, double baselineRmse) {}

    private static final class MetricTotals {
        private int trainSamples;
        private int samples;
        private double absoluteError;
        private double squaredError;
        private double baselineAbsoluteError;
        private double baselineSquaredError;

        private void add(double estimate, double actual, double baseline) {
            double error = estimate - actual;
            double baselineError = baseline - actual;
            samples++;
            absoluteError += Math.abs(error);
            squaredError += error * error;
            baselineAbsoluteError += Math.abs(baselineError);
            baselineSquaredError += baselineError * baselineError;
        }

        private double mae() { return absoluteError / samples; }
        private double rmse() { return Math.sqrt(squaredError / samples); }
        private double baselineMae() { return baselineAbsoluteError / samples; }
        private double baselineRmse() { return Math.sqrt(baselineSquaredError / samples); }
    }
}
