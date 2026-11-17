package ma.uir.awd.model;

import javax.persistence.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "app_settings")
public class AppSetting {
    @Id
    @Column(name = "id")
    private Byte id;

    @Column(name = "vat_rate_pct")
    private BigDecimal vatRatePct;

    @Column(name = "late_fee_rate_pct")
    private BigDecimal lateFeeRatePct;

    @Column(name = "currency_code", columnDefinition = "CHAR(3)")
    private String currencyCode;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "updated_by_id")
    private User updatedBy;

    public Byte getId() { return id; }
    public void setId(Byte id) { this.id = id; }

    public BigDecimal getVatRatePct() { return vatRatePct; }
    public void setVatRatePct(BigDecimal vatRatePct) { this.vatRatePct = vatRatePct; }

    public BigDecimal getLateFeeRatePct() { return lateFeeRatePct; }
    public void setLateFeeRatePct(BigDecimal lateFeeRatePct) { this.lateFeeRatePct = lateFeeRatePct; }

    public String getCurrencyCode() { return currencyCode; }
    public void setCurrencyCode(String currencyCode) { this.currencyCode = currencyCode; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public User getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(User updatedBy) { this.updatedBy = updatedBy; }
}
