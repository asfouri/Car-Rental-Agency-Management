package ma.uir.awd.web;

import ma.uir.awd.metier.AccessDeniedException;
import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.metier.Compte;
import org.apache.struts2.ActionContext;
import org.apache.struts2.ActionSupport;

import java.math.BigDecimal;
import java.time.format.DateTimeParseException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public abstract class BaseAction extends ActionSupport {
    private static final Logger LOG = Logger.getLogger(BaseAction.class.getName());
    private static final String INVALID_FIELDS = "Vérifiez les valeurs numériques et les dates.";
    private String error;

    protected abstract String run() throws Exception;

    protected String onError() throws Exception { return "error"; }

    public String getError() { return error; }

    @Override
    public final String execute() throws Exception {
        if (!ActionContext.getContext().getConversionErrors().isEmpty()) {
            error = INVALID_FIELDS;
            return onError();
        }
        try {
            return run();
        } catch (AccessDeniedException ex) {
            response().setStatus(HttpServletResponse.SC_FORBIDDEN);
            return "denied";
        } catch (BusinessException ex) {
            error = ex.getMessage();
        } catch (NumberFormatException | DateTimeParseException ex) {
            error = INVALID_FIELDS;
        } catch (Exception ex) {
            LOG.log(Level.SEVERE, "Unhandled AutoLoc action failure: " + route(), ex);
            response().setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return "failure";
        }
        return onError();
    }

    protected HttpServletRequest request() { return ActionContext.getContext().getServletRequest(); }
    protected HttpServletResponse response() { return ActionContext.getContext().getServletResponse(); }
    protected String route() { return ActionContext.getContext().getActionInvocation().getProxy().getActionName(); }
    protected Compte account() { return (Compte) request().getSession().getAttribute("account"); }
    protected Long actor() { return account().id(); }
    protected void flash(String message) { request().getSession().setAttribute("flash", message); }

    protected static String text(String value) {
        return value == null || value.isBlank() ? null : value.strip();
    }

    protected static Long positiveId(Long id) {
        if (id != null && id <= 0) throw new BusinessException("Référence invalide.");
        return id;
    }

    protected static BigDecimal decimal(String input) {
        String value = text(input);
        if (value == null) return null;
        if (!value.matches("[0-9]{1,12}([.,][0-9]{1,2})?")) throw new NumberFormatException();
        return new BigDecimal(value.replace(',', '.'));
    }

    protected static LocalDate date(String input) {
        String value = text(input);
        return value == null ? null : LocalDate.parse(value);
    }

    protected static LocalDateTime dateTime(String input) {
        String value = text(input);
        return value == null ? null : LocalDateTime.parse(value);
    }
}
