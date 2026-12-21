package ma.uir.awd.web.admin;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.Equipment;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

public class EquipmentAdminAction extends IdentifiedAction {
    private String name;
    private String description;
    private String price;
    private Equipment item;

    @StrutsParameter
    public void setName(String name) { this.name = name; }

    @StrutsParameter
    public void setDescription(String description) { this.description = description; }

    @StrutsParameter
    public void setPrice(String price) { this.price = price; }

    public Equipment getItem() { return item; }

    @Override
    protected String run() {
        return switch (route()) {
            case "admin-equipment-delete" -> {
                Services.EQUIPMENT.delete(actor(), id());
                flash("Équipement retiré du catalogue.");
                yield SUCCESS;
            }
            case "admin-equipment-restore" -> {
                Services.EQUIPMENT.restore(actor(), id());
                flash("Équipement remis au catalogue.");
                yield SUCCESS;
            }
            case "admin-equipment-save" -> {
                Services.EQUIPMENT.save(actor(), optionalId(), name, description, decimal(price));
                flash("Équipement enregistré.");
                yield SUCCESS;
            }
            default -> form();
        };
    }

    private String form() {
        Long id = optionalId();
        if (id != null) item = Services.EQUIPMENT.get(actor(), id);
        return INPUT;
    }

    @Override
    protected String onError() {
        if (!"admin-equipment-save".equals(route())) return "error";
        try {
            return form();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
    }
}
