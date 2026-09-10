package lk.jiat.ee.entity;

import jakarta.inject.Named;
import jakarta.persistence.*;
import jakarta.ws.rs.QueryParam;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.util.Date;

@Entity
@Table(name = "shipment")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "Shipment.findByTrackingNo", query = "SELECT s FROM Shipment s WHERE s.trackingNo=:trackingNo"),
        @NamedQuery(name = "Shipment.findAllActiveShipments", query = "SELECT s FROM Shipment s WHERE s.shipmentStatus.id NOT IN (7,9)"), // 7 - delivered, 9 - cancelled
        @NamedQuery(name = "Shipment.findCustomPendingShipments", query = "SELECT s FROM Shipment s WHERE s.shipmentStatus.name='CUSTOMS_HOLD'"),
        @NamedQuery(name = "Shipment.findShipmentByVendor", query = "SELECT s FROM Shipment s WHERE s.vendor.id=:vendorId")
})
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

    @Builder
    public Shipment(String trackingNo,
                    Vendor vendor,
                    String originCountry,
                    String destinationCountry,
                    ShipmentStatus shipmentStatus,
                    Date estimateDelivery,
                    Date lastUpdated) {
        this.trackingNo = trackingNo;
        this.vendor = vendor;
        this.originCountry = originCountry;
        this.destinationCountry = destinationCountry;
        this.shipmentStatus = shipmentStatus;
        this.estimateDelivery = estimateDelivery;
        this.lastUpdated = lastUpdated;
    }
}
