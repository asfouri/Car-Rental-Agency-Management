package ma.uir.awd.model;

import javax.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "ml_forecasts")
public class MlForecast {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "training_run_id", nullable = false)
    private MlTrainingRun trainingRun;

    @ManyToOne(optional = false)
    @JoinColumn(name = "category_id", nullable = false)
    private VehicleCategory category;

    @Column(name = "week_start", nullable = false)
    private LocalDate weekStart;

    @Column(name = "predicted_rentals", nullable = false, precision = 10, scale = 2)
    private BigDecimal predictedRentals;

    public Long getId() { return id; }
    public MlTrainingRun getTrainingRun() { return trainingRun; }
    public void setTrainingRun(MlTrainingRun trainingRun) { this.trainingRun = trainingRun; }
    public VehicleCategory getCategory() { return category; }
    public void setCategory(VehicleCategory category) { this.category = category; }
    public LocalDate getWeekStart() { return weekStart; }
    public void setWeekStart(LocalDate weekStart) { this.weekStart = weekStart; }
    public BigDecimal getPredictedRentals() { return predictedRentals; }
    public void setPredictedRentals(BigDecimal predictedRentals) { this.predictedRentals = predictedRentals; }
}
