package ma.uir.awd.web.client;

import ma.uir.awd.model.Invoice;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;

import java.time.LocalDate;
import java.util.Comparator;
import java.util.List;

public class MyReservationsAction extends BaseAction {
    private boolean invoiceTab;
    private List<Reservation> reservations;
    private List<Invoice> invoices;
    private LocalDate today;
    private long upcomingReservations;
    private long activeReservations;
    private Reservation nextReservation;
    private int invoiceCount;

    public boolean isInvoiceTab() { return invoiceTab; }

    public List<Reservation> getReservations() { return reservations; }

    public List<Invoice> getInvoices() { return invoices; }

    public LocalDate getToday() { return today; }
    public long getUpcomingReservations() { return upcomingReservations; }
    public long getActiveReservations() { return activeReservations; }
    public Reservation getNextReservation() { return nextReservation; }
    public int getInvoiceCount() { return invoiceCount; }

    @Override
    protected String run() {
        invoiceTab = "client-invoices".equals(route());
        reservations = Services.RESERVATIONS.mine(actor());
        invoices = Services.INVOICES.mine(actor());
        invoiceCount = invoices.size();
        today = LocalDate.now();
        upcomingReservations = reservations.stream()
                .filter(r -> "CONFIRMED".equals(r.getStatus()) && !r.getPickupDate().isBefore(today)).count();
        activeReservations = reservations.stream().filter(r -> "PICKED_UP".equals(r.getStatus())).count();
        nextReservation = reservations.stream()
                .filter(r -> "CONFIRMED".equals(r.getStatus()) && !r.getPickupDate().isBefore(today))
                .min(Comparator.comparing(Reservation::getPickupDate)).orElse(null);
        return SUCCESS;
    }
}
