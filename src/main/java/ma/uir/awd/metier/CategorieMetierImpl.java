package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import ma.uir.awd.dao.*;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static ma.uir.awd.metier.Validation.*;

public class CategorieMetierImpl extends TransactionalMetier implements ICategorieMetier {
    private final ICategorieDao categories;
    private final IUserDao users;

    public CategorieMetierImpl(ITransactionDao transactions, ICategorieDao categories, IUserDao users) {
        super(transactions);
        this.categories = categories;
        this.users = users;
    }

    public List<VehicleCategory> active() { return inTransaction(() -> categories.list(true)); }

    public List<VehicleCategory> list(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return categories.list(false);
        });
    }

    public Map<Long, Long> counts(Long actor) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            Map<Long, Long> counts = new LinkedHashMap<>();
            for (VehicleCategory category : categories.list(false)) {
                counts.put(category.getId(), categories.vehicleCount(category.getId()));
            }
            return counts;
        });
    }

    public VehicleCategory get(Long actor, Long id) {
        return inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            return found(categories.find(id), "La catégorie");
        });
    }

    public void save(Long actor, Long id, String name, String description) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            VehicleCategory category = id == null ? new VehicleCategory() : found(categories.find(id), "La catégorie");
            category.setName(required(name, 80, "Le nom"));
            category.setDescription(optional(description, 500, "La description"));
            if (id == null) categories.save(category);
            return null;
        });
    }

    public void delete(Long actor, Long id) {
        inTransaction(() -> {
            Accounts.active(users, actor, "ADMIN");
            VehicleCategory category = found(categories.find(id), "La catégorie");
            long count = categories.vehicleCount(id);
            require(count == 0, "Impossible de supprimer cette catégorie : " + count + " véhicule(s) rattaché(s).");
            categories.delete(category);
            return null;
        }, "Cette catégorie est utilisée dans l’historique.");
    }
}
