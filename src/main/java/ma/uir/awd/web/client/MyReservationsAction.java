package ma.uir.awd.web.client;

import ma.uir.awd.model.Invoice;
import ma.uir.awd.model.Reservation;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;

import java.time.LocalDate;
import java.util.List;

public class MyReservationsAction extends BaseAction {
    private boolean invoiceTab;
    private List<Reservation> reservations;
    private List<Invoice> invoices;
    private LocalDate today;

    public boolean isInvoiceTab() { return invoiceTab; }

    public List<Reservation> getReservations() { return reservations; }

    public List<Invoice> getInvoices() { return invoices; }

    public LocalDate getToday() { return today; }

    @Override
    protected String run() {
        invoiceTab = "client-invoices".equals(route());
        reservations = Services.RESERVATIONS.mine(actor());
        invoices = Services.INVOICES.mine(actor());
        today = LocalDate.now();
        return SUCCESS;
    }
}
