package ma.uir.awd.model;

import javax.persistence.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "invoices")
public class Invoice {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "invoice_number")
    private String invoiceNumber;

    @Column(name = "issued_at")
    private LocalDateTime issuedAt;

    @Column(name = "planned_rental_days")
    private int plannedRentalDays;

    @Column(name = "late_days")
    private int lateDays;

    @Column(name = "vehicle_daily_rate")
    private BigDecimal vehicleDailyRate;

    @Column(name = "rental_amount")
    private BigDecimal rentalAmount;

    @Column(name = "equipment_amount")
    private BigDecimal equipmentAmount;

    @Column(name = "late_fee_rate_pct")
    private BigDecimal lateFeeRatePct;

    @Column(name = "late_fee_amount")
    private BigDecimal lateFeeAmount;

    @Column(name = "subtotal")
    private BigDecimal subtotal;

    @Column(name = "vat_rate_pct")
    private BigDecimal vatRatePct;

    @Column(name = "vat_amount")
    private BigDecimal vatAmount;

    @Column(name = "total_amount")
    private BigDecimal totalAmount;

    @Column(name = "currency_code", columnDefinition = "CHAR(3)")
    private String currencyCode;

    @OneToOne(optional = false)
    @JoinColumn(name = "rental_id", unique = true)
    private Rental rental;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }

    public LocalDateTime getIssuedAt() { return issuedAt; }
    public void setIssuedAt(LocalDateTime issuedAt) { this.issuedAt = issuedAt; }

    public int getPlannedRentalDays() { return plannedRentalDays; }
    public void setPlannedRentalDays(int plannedRentalDays) { this.plannedRentalDays = plannedRentalDays; }

    public int getLateDays() { return lateDays; }
    public void setLateDays(int lateDays) { this.lateDays = lateDays; }

    public BigDecimal getVehicleDailyRate() { return vehicleDailyRate; }
    public void setVehicleDailyRate(BigDecimal vehicleDailyRate) { this.vehicleDailyRate = vehicleDailyRate; }

    public BigDecimal getRentalAmount() { return rentalAmount; }
    public void setRentalAmount(BigDecimal rentalAmount) { this.rentalAmount = rentalAmount; }

    public BigDecimal getEquipmentAmount() { return equipmentAmount; }
    public void setEquipmentAmount(BigDecimal equipmentAmount) { this.equipmentAmount = equipmentAmount; }

    public BigDecimal getLateFeeRatePct() { return lateFeeRatePct; }
    public void setLateFeeRatePct(BigDecimal lateFeeRatePct) { this.lateFeeRatePct = lateFeeRatePct; }

    public BigDecimal getLateFeeAmount() { return lateFeeAmount; }
    public void setLateFeeAmount(BigDecimal lateFeeAmount) { this.lateFeeAmount = lateFeeAmount; }

    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }

    public BigDecimal getVatRatePct() { return vatRatePct; }
    public void setVatRatePct(BigDecimal vatRatePct) { this.vatRatePct = vatRatePct; }

    public BigDecimal getVatAmount() { return vatAmount; }
    public void setVatAmount(BigDecimal vatAmount) { this.vatAmount = vatAmount; }

    public BigDecimal getTotalAmount() { return totalAmount; }
    public void setTotalAmount(BigDecimal totalAmount) { this.totalAmount = totalAmount; }

    public String getCurrencyCode() { return currencyCode; }
    public void setCurrencyCode(String currencyCode) { this.currencyCode = currencyCode; }

    public Rental getRental() { return rental; }
    public void setRental(Rental rental) { this.rental = rental; }
}
