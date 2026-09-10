package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "shipment_status")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "ShipmentStatus.getAllStatus", query = "SELECT ss FROM ShipmentStatus ss"),
        @NamedQuery(name = "ShipmentStatus.findShipmentStatus", query = "SELECT ss FROM ShipmentStatus ss WHERE ss.name=:name")
})
public class ShipmentStatus {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    private String name;

    public ShipmentStatus(String name) {
        this.name = name;
    }
}
