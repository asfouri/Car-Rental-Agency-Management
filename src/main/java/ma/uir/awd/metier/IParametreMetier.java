package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

public interface IParametreMetier {
    AppSetting get(Long actor);
    void save(Long actor, BigDecimal vat, BigDecimal lateFee);
}
