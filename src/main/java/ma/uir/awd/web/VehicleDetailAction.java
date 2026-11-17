package ma.uir.awd.web.client;
import com.opensymphony.xwork2.ActionSupport;
import ma.uir.awd.model.Vehicle;
public class VehicleDetailAction extends ActionSupport {
    private Long id;
    private Vehicle vehicule;
    public String execute() {
        vehicule = new Vehicle(); vehicule.setId(1L); vehicule.setMarque("Hyundai"); vehicule.setModele("Tucson"); vehicule.setCarburant("Diesel"); vehicule.setBoite("Automatique"); vehicule.setPlaces(5); vehicule.setTarifJour(550.0); vehicule.setStatut("Disponible");
        return SUCCESS;
    }
    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public Vehicle getVehicule() { return vehicule; }
}