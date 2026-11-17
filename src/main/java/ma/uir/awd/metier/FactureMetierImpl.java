package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

import static ma.uir.awd.metier.Validation.*;

public class FactureMetierImpl extends TransactionalMetier implements IFactureMetier {
    private final IFactureDao invoices;
    private final IUserDao users;

    public FactureMetierImpl(ITransactionDao transactions, IFactureDao invoices, IUserDao users) {
        super(transactions);
        this.invoices = invoices;
        this.users = users;
    }

    public List<Invoice> mine(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "CUSTOMER");
            return invoices.byCustomer(actor);
        });
    }

    public Invoice get(Long actor, Long id) {
        return inTransaction(() -> {
            Compte account = Compte.from(Accounts.active(users, actor, "ADMIN", "AGENT", "CUSTOMER"));
            Invoice invoice = found(invoices.find(id), "La facture");
            Rental rental = invoice.getRental();
            authorize(account.isAdmin()
                    || (account.isCustomer() && actor.equals(rental.getReservation().getCustomer().getId()))
                    || (account.isAgent() && (actor.equals(rental.getPickupAgent().getId())
                        || (rental.getReturnAgent() != null && actor.equals(rental.getReturnAgent().getId())))));
            return invoice;
        });
    }

    static Invoice calculate(Rental rental, AppSetting settings, LocalDateTime issuedAt) {
        Reservation reservation = rental.getReservation();
        int days = Math.toIntExact(ChronoUnit.DAYS.between(reservation.getPickupDate(), reservation.getPlannedReturnDate()));
        int lateDays = Math.max(0, Math.toIntExact(ChronoUnit.DAYS.between(reservation.getPlannedReturnDate(),
                rental.getReturnedAt().toLocalDate())));
        BigDecimal rate = reservation.getVehicleDailyRate();
        BigDecimal rentalAmount = rate.multiply(BigDecimal.valueOf(days));
        BigDecimal equipmentAmount = reservation.getEquipmentLines().stream()
                .map(line -> line.getBookedDailyPrice().multiply(BigDecimal.valueOf(line.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add).multiply(BigDecimal.valueOf(days));
        BigDecimal lateAmount = percentage(rate.multiply(BigDecimal.valueOf(lateDays)), settings.getLateFeeRatePct());
        BigDecimal subtotal = rentalAmount.add(equipmentAmount).add(lateAmount);
        BigDecimal vat = percentage(subtotal, settings.getVatRatePct());
        BigDecimal total = subtotal.add(vat);
        require(total.compareTo(new BigDecimal("9999999999.99")) <= 0, "Le total de la facture dépasse la limite autorisée.");
        Invoice invoice = new Invoice();
        invoice.setRental(rental);
        invoice.setInvoiceNumber("F-" + rental.getId());
        invoice.setIssuedAt(issuedAt);
        invoice.setPlannedRentalDays(days);
        invoice.setLateDays(lateDays);
        invoice.setVehicleDailyRate(rate);
        invoice.setRentalAmount(rentalAmount);
        invoice.setEquipmentAmount(equipmentAmount);
        invoice.setLateFeeRatePct(settings.getLateFeeRatePct());
        invoice.setLateFeeAmount(lateAmount);
        invoice.setSubtotal(subtotal);
        invoice.setVatRatePct(settings.getVatRatePct());
        invoice.setVatAmount(vat);
        invoice.setTotalAmount(total);
        invoice.setCurrencyCode(settings.getCurrencyCode());
        return invoice;
    }

    private static BigDecimal percentage(BigDecimal amount, BigDecimal percent) {
        return amount.multiply(percent).movePointLeft(2).setScale(2, RoundingMode.HALF_UP);
    }
}
