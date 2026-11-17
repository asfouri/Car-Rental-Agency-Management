package ma.uir.awd.web;

import ma.uir.awd.model.Equipment;
import ma.uir.awd.model.Vehicle;

import java.util.List;

public class VehicleDetailAction extends IdentifiedAction {
    private Vehicle vehicle;
    private List<Equipment> availableEquipment;

    public Vehicle getVehicle() { return vehicle; }

    public List<Equipment> getAvailableEquipment() { return availableEquipment; }

    @Override
    protected String run() {
        vehicle = Services.VEHICLES.publicVehicle(id());
        availableEquipment = Services.EQUIPMENT.active();
        return SUCCESS;
    }
}
