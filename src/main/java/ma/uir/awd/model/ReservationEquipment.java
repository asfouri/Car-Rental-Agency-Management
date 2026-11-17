package ma.uir.awd.model;

import javax.persistence.*;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Objects;

@Entity
@Table(name = "reservation_equipment")
public class ReservationEquipment {
    @Embeddable
    public static class Key implements Serializable {
        @Column(name = "reservation_id")
        private Long reservationId;
        @Column(name = "equipment_id")
        private Long equipmentId;

        @Override
        public boolean equals(Object other) {
            return other instanceof Key key && Objects.equals(reservationId, key.reservationId)
                    && Objects.equals(equipmentId, key.equipmentId);
        }

        @Override
        public int hashCode() { return Objects.hash(reservationId, equipmentId); }
    }

    @EmbeddedId
    private Key id = new Key();

    @MapsId("reservationId")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "reservation_id")
    private Reservation reservation;

    @MapsId("equipmentId")
    @ManyToOne(optional = false)
    @JoinColumn(name = "equipment_id")
    private Equipment equipment;

    @Column(name = "quantity")
    private short quantity;

    @Column(name = "booked_daily_price")
    private BigDecimal bookedDailyPrice;

    protected ReservationEquipment() {}

    public ReservationEquipment(Reservation reservation, Equipment equipment) {
        this.reservation = reservation;
        this.equipment = equipment;
        quantity = 1;
        bookedDailyPrice = equipment.getDailyPrice();
    }

    public Equipment getEquipment() { return equipment; }
    public short getQuantity() { return quantity; }
    public BigDecimal getBookedDailyPrice() { return bookedDailyPrice; }
}
