package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

import static ma.uir.awd.metier.Validation.*;

public class ParametreMetierImpl extends TransactionalMetier implements IParametreMetier {
    private final IParametreDao settings;
    private final IUserDao users;

    public ParametreMetierImpl(ITransactionDao transactions, IParametreDao settings, IUserDao users) {
        super(transactions);
        this.settings = settings;
        this.users = users;
    }

    public AppSetting get(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return found(settings.current(), "La configuration");
        });
    }

    public void save(Long actor, BigDecimal vat, BigDecimal lateFee) {
        inTransaction(() -> {
            User admin = Accounts.active(users, actor, "ADMIN");
            AppSetting app = found(settings.current(), "La configuration");
            app.setVatRatePct(money(vat, "100", "Le taux de TVA"));
            app.setLateFeeRatePct(money(lateFee, "9999.99", "La pénalité"));
            app.setUpdatedAt(LocalDateTime.now());
            app.setUpdatedBy(admin);
            return null;
        });
    }
}
