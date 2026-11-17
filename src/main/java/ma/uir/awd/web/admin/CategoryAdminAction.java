package ma.uir.awd.web.admin;
import com.opensymphony.xwork2.ActionSupport;
import ma.uir.awd.model.VehicleCategory;
import java.util.ArrayList;
import java.util.List;
public class CategoryAdminAction extends ActionSupport {
    private List<VehicleCategory> categories = new ArrayList<>();
    public String list() {
        VehicleCategory c1 = new VehicleCategory(); c1.setNom("SUV"); c1.setDescription("Confort et espace");
        VehicleCategory c2 = new VehicleCategory(); c2.setNom("Citadine"); c2.setDescription("Compactes faciles à garer");
        categories.add(c1); categories.add(c2);
        return SUCCESS;
    }
    public List<VehicleCategory> getCategories() { return categories; }
}