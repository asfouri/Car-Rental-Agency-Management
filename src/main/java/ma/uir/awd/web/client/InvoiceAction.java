package ma.uir.awd.web.client;

import ma.uir.awd.model.Invoice;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;

public class InvoiceAction extends IdentifiedAction {
    private Invoice invoice;

    public Invoice getInvoice() { return invoice; }

    @Override
    protected String run() {
        invoice = Services.INVOICES.get(actor(), id());
        return SUCCESS;
    }
}
