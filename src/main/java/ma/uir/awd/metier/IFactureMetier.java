package ma.uir.awd.metier;

import ma.uir.awd.model.*;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

public interface IFactureMetier {
    List<Invoice> mine(Long actor);
    Invoice get(Long actor, Long id);
}
