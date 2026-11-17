package ma.uir.awd.web.agent;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.metier.IVehiculeMetier.Details;
import ma.uir.awd.model.Vehicle;
import ma.uir.awd.model.VehicleCategory;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.PhotoStorage;
import ma.uir.awd.web.Services;
import org.apache.struts2.action.UploadedFilesAware;
import org.apache.struts2.dispatcher.multipart.UploadedFile;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;

public class VehicleAdminAction extends IdentifiedAction implements UploadedFilesAware {
    private Long category;
    private String brand;
    private String model;
    private String plate;
    private String fuel;
    private String gearbox;
    private Integer seats;
    private String rate;
    private Integer mileage;
    private boolean maintenance;
    private List<Vehicle> vehicles;
    private Vehicle vehicle;
    private List<VehicleCategory> categories;

    @StrutsParameter
    public void setCategory(Long category) { this.category = category; }

    @StrutsParameter
    public void setBrand(String brand) { this.brand = brand; }

    @StrutsParameter
    public void setModel(String model) { this.model = model; }

    @StrutsParameter
    public void setPlate(String plate) { this.plate = plate; }

    @StrutsParameter
    public void setFuel(String fuel) { this.fuel = fuel; }

    @StrutsParameter
    public void setGearbox(String gearbox) { this.gearbox = gearbox; }

    @StrutsParameter
    public void setSeats(Integer seats) { this.seats = seats; }

    @StrutsParameter
    public void setRate(String rate) { this.rate = rate; }

    @StrutsParameter
    public void setMileage(Integer mileage) { this.mileage = mileage; }

    @StrutsParameter
    public void setMaintenance(boolean maintenance) { this.maintenance = maintenance; }

    public List<Vehicle> getVehicles() { return vehicles; }

    public Vehicle getVehicle() { return vehicle; }

    public List<VehicleCategory> getCategories() { return categories; }
    private List<UploadedFile> uploads = List.of();

    @Override
    public void withUploadedFiles(List<UploadedFile> files) { uploads = List.copyOf(files); }

    @Override
    protected String run() throws Exception {
        return switch (route()) {
            case "agent-vehicle" -> form();
            case "agent-vehicle-save" -> {
                save();
                flash("Véhicule enregistré.");
                yield "saved";
            }
            case "agent-vehicle-delete" -> {
                Services.VEHICLES.delete(actor(), id());
                flash("Véhicule retiré de la flotte.");
                yield "saved";
            }
            default -> list();
        };
    }

    private void save() throws Exception {
        if (hasErrors() || uploads.size() > 1) {
            throw new BusinessException("Choisissez une seule image JPG ou PNG de 2 Mo maximum.");
        }
        Long categoryId = positiveId(category);
        if (categoryId == null) throw new BusinessException("Choisissez une catégorie.");
        String photo = uploads.isEmpty() ? null : PhotoStorage.store(uploads.get(0));
        try {
            Services.VEHICLES.save(actor(), optionalId(), new Details(categoryId, brand, model,
                    plate, text(fuel), text(gearbox), seats, decimal(rate),
                    mileage, maintenance, photo));
        } catch (RuntimeException error) {
            try {
                PhotoStorage.discard(photo);
            } catch (java.io.IOException cleanup) {
                error.addSuppressed(cleanup);
            }
            throw error;
        }
    }

    private String list() {
        vehicles = Services.VEHICLES.fleet(actor());
        return SUCCESS;
    }

    private String form() {
        Long id = optionalId();
        if (id != null) vehicle = Services.VEHICLES.get(actor(), id);
        categories = Services.CATEGORIES.active();
        return INPUT;
    }

    @Override
    protected String onError() {
        try {
            if ("agent-vehicle-save".equals(route())) return form();
            if ("agent-vehicle-delete".equals(route())) return list();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
        return "error";
    }
}
