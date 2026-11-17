package ma.uir.awd.web.client;
import com.opensymphony.xwork2.ActionSupport;
import ma.uir.awd.model.Vehicle;
import java.util.ArrayList;
import java.util.List;
public class VehicleCatalogAction extends ActionSupport {
    private List<Vehicle> vehicules = new ArrayList<>();
    private String categorie;
    public String execute() {
        Vehicle v1 = new Vehicle(); v1.setId(1L); v1.setMarque("Dacia"); v1.setModele("Logan"); v1.setCarburant("Diesel"); v1.setBoite("Manuelle"); v1.setPlaces(5); v1.setTarifJour(250.0); v1.setStatut("Disponible");
        Vehicle v2 = new Vehicle(); v2.setId(2L); v2.setMarque("Renault"); v2.setModele("Clio"); v2.setCarburant("Essence"); v2.setBoite("Manuelle"); v2.setPlaces(5); v2.setTarifJour(300.0); v2.setStatut("Disponible");
        Vehicle v3 = new Vehicle(); v3.setId(3L); v3.setMarque("Hyundai"); v3.setModele("Tucson"); v3.setCarburant("Diesel"); v3.setBoite("Automatique"); v3.setPlaces(5); v3.setTarifJour(550.0); v3.setStatut("Disponible");

        if (categorie == null || categorie.isEmpty()) {
            vehicules.add(v1); vehicules.add(v2); vehicules.add(v3);
        } else if (categorie.equals("SUV")) { vehicules.add(v3); }
        else if (categorie.equals("Citadine")) { vehicules.add(v2); }
        else if (categorie.equals("Économique")) { vehicules.add(v1); }
        return SUCCESS;
    }
    public List<Vehicle> getVehicules() { return vehicules; }
    public String getCategorie() { return categorie; } public void setCategorie(String categorie) { this.categorie = categorie; }
}