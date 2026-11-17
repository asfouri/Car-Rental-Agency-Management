package ma.uir.awd.web.agent;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.Rental;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

public class ReturnAction extends IdentifiedAction {
    private String returnedAt;
    private Integer mileage;
    private String fuel;
    private Rental rental;
    private LocalDateTime now;

    @StrutsParameter
    public void setReturnedAt(String returnedAt) { this.returnedAt = returnedAt; }

    @StrutsParameter
    public void setMileage(Integer mileage) { this.mileage = mileage; }

    @StrutsParameter
    public void setFuel(String fuel) { this.fuel = fuel; }

    public Rental getRental() { return rental; }

    public LocalDateTime getNow() { return now; }
    private Long invoiceId;

    @Override
    protected String run() {
        if ("agent-return".equals(route())) return form();
        invoiceId = Services.RENTALS.returnVehicle(actor(), id(), dateTime(returnedAt), mileage, decimal(fuel));
        flash("Retour enregistré. La facture a été générée.");
        return SUCCESS;
    }

    public Long getInvoiceId() { return invoiceId; }

    private String form() {
        rental = Services.RENTALS.forReturn(actor(), id());
        now = LocalDateTime.now().truncatedTo(ChronoUnit.SECONDS);
        return INPUT;
    }

    @Override
    protected String onError() {
        try {
            return form();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
    }
}
