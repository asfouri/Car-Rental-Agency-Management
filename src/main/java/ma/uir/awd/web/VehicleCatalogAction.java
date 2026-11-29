package ma.uir.awd.web;

import ma.uir.awd.metier.IVehiculeMetier.Search;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.model.VehicleCategory;
import ma.uir.awd.metier.Compte;
import ma.uir.awd.metier.IRecommendationMetier;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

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
    private List<Vehicle> recommendedVehicles = List.of();
    private List<Vehicle> otherVehicles = List.of();
    private boolean personalizedRecommendations;
    private boolean popularRecommendations;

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
    public List<Vehicle> getRecommendedVehicles() { return recommendedVehicles; }
    public List<Vehicle> getOtherVehicles() { return otherVehicles; }
    public int getOtherVehicleCount() { return otherVehicles.size(); }
    public boolean isPersonalizedRecommendations() { return personalizedRecommendations; }
    public boolean isPopularRecommendations() { return popularRecommendations; }

    @Override
    protected String run() {
        categories = Services.CATEGORIES.active();
        Search filter = new Search(positiveId(category), text(fuel), text(gearbox),
                decimal(min), decimal(max), date(start), date(end));
        vehicles = Services.VEHICLES.search(filter);
        Compte current = account();
        IRecommendationMetier.Selection selection = current != null && current.isCustomer()
                ? Services.RECOMMENDATIONS.forCustomer(actor(), filter, 3)
                : Services.RECOMMENDATIONS.popular(filter, 3);
        recommendedVehicles = selection.vehicles();
        personalizedRecommendations = selection.personalized();
        popularRecommendations = selection.popular();
        Set<Long> recommendedIds = recommendedVehicles.stream().map(Vehicle::getId).collect(Collectors.toSet());
        otherVehicles = vehicles.stream().filter(vehicle -> !recommendedIds.contains(vehicle.getId())).toList();
        return SUCCESS;
    }

    @Override
    protected String onError() { return SUCCESS; }
}
