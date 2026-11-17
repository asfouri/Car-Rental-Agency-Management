package ma.uir.awd.web.admin;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.VehicleCategory;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;
import java.util.Map;

public class CategoryAdminAction extends IdentifiedAction {
    private String name;
    private String description;
    private List<VehicleCategory> categories;
    private Map<Long, Long> counts;
    private VehicleCategory category;

    @StrutsParameter
    public void setName(String name) { this.name = name; }

    @StrutsParameter
    public void setDescription(String description) { this.description = description; }

    public List<VehicleCategory> getCategories() { return categories; }

    public Map<Long, Long> getCounts() { return counts; }

    public VehicleCategory getCategory() { return category; }

    @Override
    protected String run() {
        return switch (route()) {
            case "admin-category" -> form();
            case "admin-category-save" -> {
                Services.CATEGORIES.save(actor(), optionalId(), name, description);
                flash("Catégorie enregistrée.");
                yield "saved";
            }
            case "admin-category-delete" -> {
                Services.CATEGORIES.delete(actor(), id());
                flash("Catégorie supprimée.");
                yield "saved";
            }
            default -> list();
        };
    }

    private String list() {
        categories = Services.CATEGORIES.list(actor());
        counts = Services.CATEGORIES.counts(actor());
        return SUCCESS;
    }

    private String form() {
        Long id = optionalId();
        if (id != null) category = Services.CATEGORIES.get(actor(), id);
        return INPUT;
    }

    @Override
    protected String onError() {
        try {
            if ("admin-category-save".equals(route())) return form();
            if ("admin-category-delete".equals(route())) return list();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
        return "error";
    }
}
