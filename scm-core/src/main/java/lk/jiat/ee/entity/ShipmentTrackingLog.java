package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "shipment_tracking_log")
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
    @Column(name = "status_update")
    private String statusUpdate;
    @Column(name = "updated_at")
    private Instant updatedAt;
}
