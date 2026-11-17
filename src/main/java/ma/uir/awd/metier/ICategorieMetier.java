package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public interface ICategorieMetier {
    List<VehicleCategory> active();
    List<VehicleCategory> list(Long actor);
    Map<Long, Long> counts(Long actor);
    VehicleCategory get(Long actor, Long id);
    void save(Long actor, Long id, String name, String description);
    void delete(Long actor, Long id);
}
