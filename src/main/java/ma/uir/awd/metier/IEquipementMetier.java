package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.util.List;

public interface IEquipementMetier {
    List<Equipment> active();
    List<Equipment> list(Long actor);
    Equipment get(Long actor, Long id);
    void save(Long actor, Long id, String name, String description, BigDecimal price);
    void delete(Long actor, Long id);
    void restore(Long actor, Long id);
}
