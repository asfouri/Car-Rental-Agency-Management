package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.util.List;

public interface IEquipementDao {
    Equipment find(Long id);
    List<Equipment> list(boolean activeOnly);
    void save(Equipment equipment);
}
