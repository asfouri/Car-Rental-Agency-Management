package ma.uir.awd.dao;

import ma.uir.awd.model.*;
import java.time.LocalDateTime;
import java.util.List;

public interface IFactureDao {
    Invoice find(Long id);
    List<Invoice> byCustomer(Long id);
    List<Invoice> forPeriod(LocalDateTime start, LocalDateTime end);
    void save(Invoice invoice);
}
