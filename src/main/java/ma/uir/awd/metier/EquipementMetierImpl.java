package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.math.BigDecimal;
import java.util.List;

import static ma.uir.awd.metier.Validation.*;

public class EquipementMetierImpl extends TransactionalMetier implements IEquipementMetier {
    private final IEquipementDao equipment;
    private final IUserDao users;

    public EquipementMetierImpl(ITransactionDao transactions, IEquipementDao equipment, IUserDao users) {
        super(transactions);
        this.equipment = equipment;
        this.users = users;
    }

    public List<Equipment> active() { return inTransaction(() -> equipment.list(true)); }

    public List<Equipment> list(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return equipment.list(true);
        });
    }

    public Equipment get(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return found(equipment.find(id), "L’équipement");
        });
    }

    public void save(Long actor, Long id, String name, String description, BigDecimal price) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            Equipment item = id == null ? new Equipment() : found(equipment.find(id), "L’équipement");
            item.setName(required(name, 100, "Le nom"));
            item.setDescription(optional(description, 500, "La description"));
            item.setDailyPrice(money(price, "99999999.99", "Le prix"));
            item.setActive(true);
            if (id == null) equipment.save(item);
            return null;
        });
    }

    public void delete(Long actor, Long id) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            found(equipment.find(id), "L’équipement").setActive(false);
            return null;
        });
    }
}
