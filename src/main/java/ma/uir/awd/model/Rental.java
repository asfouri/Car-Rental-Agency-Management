package ma.uir.awd.model;

import javax.persistence.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "rentals")
public class Rental {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "pickup_at")
    private LocalDateTime pickupAt;

    @Column(name = "returned_at")
    private LocalDateTime returnedAt;

    @Column(name = "pickup_mileage")
    private int pickupMileage;

    @Column(name = "return_mileage")
    private Integer returnMileage;

    @Column(name = "pickup_fuel_pct")
    private BigDecimal pickupFuelPct;

    @Column(name = "return_fuel_pct")
    private BigDecimal returnFuelPct;

    @Column(name = "status")
    private String status;

    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @OneToOne(optional = false)
    @JoinColumn(name = "reservation_id", unique = true)
    private Reservation reservation;

    @ManyToOne(optional = false)
    @JoinColumn(name = "category_id_snapshot")
    private VehicleCategory categorySnapshot;

    @ManyToOne(optional = false)
    @JoinColumn(name = "pickup_agent_id")
    private User pickupAgent;

    @ManyToOne
    @JoinColumn(name = "return_agent_id")
    private User returnAgent;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public LocalDateTime getPickupAt() { return pickupAt; }
    public void setPickupAt(LocalDateTime pickupAt) { this.pickupAt = pickupAt; }

    public LocalDateTime getReturnedAt() { return returnedAt; }
    public void setReturnedAt(LocalDateTime returnedAt) { this.returnedAt = returnedAt; }

    public int getPickupMileage() { return pickupMileage; }
    public void setPickupMileage(int pickupMileage) { this.pickupMileage = pickupMileage; }

    public Integer getReturnMileage() { return returnMileage; }
    public void setReturnMileage(Integer returnMileage) { this.returnMileage = returnMileage; }

    public BigDecimal getPickupFuelPct() { return pickupFuelPct; }
    public void setPickupFuelPct(BigDecimal pickupFuelPct) { this.pickupFuelPct = pickupFuelPct; }

    public BigDecimal getReturnFuelPct() { return returnFuelPct; }
    public void setReturnFuelPct(BigDecimal returnFuelPct) { this.returnFuelPct = returnFuelPct; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public Reservation getReservation() { return reservation; }
    public void setReservation(Reservation reservation) { this.reservation = reservation; }

    public VehicleCategory getCategorySnapshot() { return categorySnapshot; }
    public void setCategorySnapshot(VehicleCategory categorySnapshot) { this.categorySnapshot = categorySnapshot; }

    public User getPickupAgent() { return pickupAgent; }
    public void setPickupAgent(User pickupAgent) { this.pickupAgent = pickupAgent; }

    public User getReturnAgent() { return returnAgent; }
    public void setReturnAgent(User returnAgent) { this.returnAgent = returnAgent; }
}
