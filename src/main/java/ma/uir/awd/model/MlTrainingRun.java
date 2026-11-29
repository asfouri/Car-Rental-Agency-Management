package ma.uir.awd.model;

import javax.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "ml_training_runs")
public class MlTrainingRun {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "task_type", nullable = false, length = 60)
    private String taskType = "RENTAL_DEMAND_FORECAST";

    @Column(name = "algorithm", nullable = false, length = 100)
    private String algorithm;

    @Column(name = "baseline_algorithm", nullable = false, length = 100)
    private String baselineAlgorithm;

    @Column(name = "status", nullable = false, length = 20)
    private String status;

    @Column(name = "train_samples", nullable = false)
    private int trainSamples;

    @Column(name = "test_samples", nullable = false)
    private int testSamples;

    @Column(name = "mae", precision = 12, scale = 4)
    private BigDecimal mae;

    @Column(name = "rmse", precision = 12, scale = 4)
    private BigDecimal rmse;

    @Column(name = "baseline_mae", precision = 12, scale = 4)
    private BigDecimal baselineMae;

    @Column(name = "baseline_rmse", precision = 12, scale = 4)
    private BigDecimal baselineRmse;

    @Column(name = "model_file_path", length = 500)
    private String modelFilePath;

    @ManyToOne(optional = false)
    @JoinColumn(name = "triggered_by_id", nullable = false)
    private User triggeredBy;

    @Column(name = "started_at", nullable = false)
    private LocalDateTime startedAt;

    @Column(name = "finished_at")
    private LocalDateTime finishedAt;

    @Column(name = "error_message", columnDefinition = "TEXT")
    private String errorMessage;

    public Long getId() { return id; }
    public String getTaskType() { return taskType; }
    public void setTaskType(String taskType) { this.taskType = taskType; }
    public String getAlgorithm() { return algorithm; }
    public void setAlgorithm(String algorithm) { this.algorithm = algorithm; }
    public String getBaselineAlgorithm() { return baselineAlgorithm; }
    public void setBaselineAlgorithm(String baselineAlgorithm) { this.baselineAlgorithm = baselineAlgorithm; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public int getTrainSamples() { return trainSamples; }
    public void setTrainSamples(int trainSamples) { this.trainSamples = trainSamples; }
    public int getTestSamples() { return testSamples; }
    public void setTestSamples(int testSamples) { this.testSamples = testSamples; }
    public BigDecimal getMae() { return mae; }
    public void setMae(BigDecimal mae) { this.mae = mae; }
    public BigDecimal getRmse() { return rmse; }
    public void setRmse(BigDecimal rmse) { this.rmse = rmse; }
    public BigDecimal getBaselineMae() { return baselineMae; }
    public void setBaselineMae(BigDecimal baselineMae) { this.baselineMae = baselineMae; }
    public BigDecimal getBaselineRmse() { return baselineRmse; }
    public void setBaselineRmse(BigDecimal baselineRmse) { this.baselineRmse = baselineRmse; }
    public String getModelFilePath() { return modelFilePath; }
    public void setModelFilePath(String modelFilePath) { this.modelFilePath = modelFilePath; }
    public User getTriggeredBy() { return triggeredBy; }
    public void setTriggeredBy(User triggeredBy) { this.triggeredBy = triggeredBy; }
    public LocalDateTime getStartedAt() { return startedAt; }
    public void setStartedAt(LocalDateTime startedAt) { this.startedAt = startedAt; }
    public LocalDateTime getFinishedAt() { return finishedAt; }
    public void setFinishedAt(LocalDateTime finishedAt) { this.finishedAt = finishedAt; }
    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
}
