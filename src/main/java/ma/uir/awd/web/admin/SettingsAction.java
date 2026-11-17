package ma.uir.awd.web.admin;

import ma.uir.awd.model.AppSetting;
import ma.uir.awd.model.Equipment;
import ma.uir.awd.web.BaseAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;

public class SettingsAction extends BaseAction {
    private String vat;
    private String lateFee;
    private AppSetting settings;
    private List<Equipment> equipment;

    @StrutsParameter
    public void setVat(String vat) { this.vat = vat; }

    @StrutsParameter
    public void setLateFee(String lateFee) { this.lateFee = lateFee; }

    public AppSetting getSettings() { return settings; }

    public List<Equipment> getEquipment() { return equipment; }

    @Override
    protected String run() {
        if ("admin-settings-save".equals(route())) {
            Services.SETTINGS.save(actor(), decimal(vat), decimal(lateFee));
            flash("Paramètres enregistrés.");
            return "saved";
        }
        return form();
    }

    private String form() {
        settings = Services.SETTINGS.get(actor());
        equipment = Services.EQUIPMENT.list(actor());
        return SUCCESS;
    }

    @Override
    protected String onError() { return form(); }
}
