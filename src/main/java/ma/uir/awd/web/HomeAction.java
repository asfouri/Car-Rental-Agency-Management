package ma.uir.awd.web;

import ma.uir.awd.metier.IVehiculeMetier.Search;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.model.VehicleCategory;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class HomeAction extends BaseAction {
    private List<VehicleCategory> categories;
    private List<Vehicle> vehicles;

    public List<VehicleCategory> getCategories() { return categories; }

    public List<Vehicle> getVehicles() { return vehicles; }

    @Override
    protected String run() {
        categories = Services.CATEGORIES.active();
        Map<String, Vehicle> featured = new LinkedHashMap<>();
        for (Vehicle vehicle : Services.VEHICLES.search(new Search(null, null, null, null, null, null, null))) {
            featured.putIfAbsent(vehicle.getName(), vehicle);
            if (featured.size() == 4) break;
        }
        vehicles = List.copyOf(featured.values());
        return SUCCESS;
    }
}
