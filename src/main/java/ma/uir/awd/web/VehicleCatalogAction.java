package ma.uir.awd.web;

import ma.uir.awd.metier.IVehiculeMetier.Search;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.model.VehicleCategory;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;

public class VehicleCatalogAction extends BaseAction {
    private Long category;
    private String fuel;
    private String gearbox;
    private String min;
    private String max;
    private String start;
    private String end;
    private List<VehicleCategory> categories;
    private List<Vehicle> vehicles;

    @StrutsParameter
    public void setCategory(Long category) { this.category = category; }

    @StrutsParameter
    public void setFuel(String fuel) { this.fuel = fuel; }

    @StrutsParameter
    public void setGearbox(String gearbox) { this.gearbox = gearbox; }

    @StrutsParameter
    public void setMin(String min) { this.min = min; }

    @StrutsParameter
    public void setMax(String max) { this.max = max; }

    @StrutsParameter
    public void setStart(String start) { this.start = start; }

    @StrutsParameter
    public void setEnd(String end) { this.end = end; }

    public List<VehicleCategory> getCategories() { return categories; }

    public List<Vehicle> getVehicles() { return vehicles; }

    @Override
    protected String run() {
        categories = Services.CATEGORIES.active();
        vehicles = Services.VEHICLES.search(new Search(positiveId(category), text(fuel), text(gearbox),
                decimal(min), decimal(max), date(start), date(end)));
        return SUCCESS;
    }

    @Override
    protected String onError() { return SUCCESS; }
}
