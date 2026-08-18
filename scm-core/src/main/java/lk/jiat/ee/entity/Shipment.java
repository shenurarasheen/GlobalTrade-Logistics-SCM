package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@Entity
@Table(name = "shipment")
@Getter
@Setter
@NoArgsConstructor
public class Shipment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @Column(name = "tracking_no")
    private String trackingNo;
    @JoinColumn(name = "vendor_id")
    @ManyToOne(fetch = FetchType.EAGER)
    private Vendor vendor;
    @Column(name = "origin_country")
    private String originCountry;
    @Column(name = "destination_country")
    private String destinationCountry;
    @JoinColumn(name = "shipment_status_id")
    @ManyToOne(fetch = FetchType.EAGER)
    private ShipmentStatus shipmentStatus;
    @Column(name = "estimate_delivery")
    private Date estimateDelivery;
    @Column(name = "last_updated")
    private Date lastUpdated;
}
