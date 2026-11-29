package ma.uir.awd.web;

import ma.uir.awd.metier.IVehiculeMetier.Search;
import ma.uir.awd.metier.Compte;
import ma.uir.awd.metier.IRecommendationMetier;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.model.VehicleCategory;

import java.util.List;

public class HomeAction extends BaseAction {
    private List<VehicleCategory> categories;
    private List<Vehicle> vehicles;
    private boolean personalizedRecommendations;
    private boolean popularRecommendations;

    public List<VehicleCategory> getCategories() { return categories; }

    public List<Vehicle> getVehicles() { return vehicles; }
    public boolean isPersonalizedRecommendations() { return personalizedRecommendations; }
    public boolean isPopularRecommendations() { return popularRecommendations; }

    @Override
    protected String run() {
        categories = Services.CATEGORIES.active();
        Search filter = new Search(null, null, null, null, null, null, null);
        Compte current = account();
        IRecommendationMetier.Selection selection = current != null && current.isCustomer()
                ? Services.RECOMMENDATIONS.forCustomer(actor(), filter, 4)
                : Services.RECOMMENDATIONS.popular(filter, 4);
        vehicles = selection.vehicles();
        personalizedRecommendations = selection.personalized();
        popularRecommendations = selection.popular();
        return SUCCESS;
    }
}
