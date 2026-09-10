package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@Entity
@Table(name = "shipment_tracking_logs")
@Getter
@Setter
@NoArgsConstructor
public class ShipmentTrackingLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @JoinColumn(name = "shipment_id")
    @ManyToOne
    private Shipment shipment;
    private String location;
    @Enumerated(EnumType.STRING)
    private PerformedAction action;
    @Column(name = "status_update")
    private String statusUpdate;
    @Column(name = "updated_at")
    private Date updatedAt;

    public ShipmentTrackingLog(Shipment shipment, String location, PerformedAction action, String statusUpdate) {
        this.shipment = shipment;
        this.location = location;
        this.action = action;
        this.statusUpdate = statusUpdate;
        this.updatedAt = new Date();
    }
}
