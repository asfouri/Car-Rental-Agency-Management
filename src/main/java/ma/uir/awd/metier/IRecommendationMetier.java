package ma.uir.awd.metier;

import ma.uir.awd.model.Vehicle;
import java.util.List;

public interface IRecommendationMetier {
    record Selection(List<Vehicle> vehicles, boolean personalized, boolean popular) {}

    Selection forCustomer(Long actor, IVehiculeMetier.Search filter, int limit);
    Selection popular(IVehiculeMetier.Search filter, int limit);
}
