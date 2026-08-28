package lk.jiat.ee.entity;

import jakarta.persistence.*;
import jdk.jfr.Name;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@Entity
@Table(name = "customs_documents")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "CustomsDocument.getAll", query = "SELECT d FROM CustomsDocument d"),
        @NamedQuery(name = "CustomsDocument.findDocsByShipmentId", query = "SELECT d FROM CustomsDocument d WHERE d.shipment.id=:id"),
        @NamedQuery(name = "CustomsDocument.findByStatus", query = "SELECT d FROM CustomsDocument d WHERE d.clearanceStatus=:status"),
        @NamedQuery(name = "CustomsDocument.findExpiredDocs", query = "SELECT d FROM CustomsDocument d WHERE d.clearanceStatus IN (:status1, :status2) AND d.expirationDate<:today"),
        @NamedQuery(name = "CustomsDocument.findVendorDocs", query = "SELECT d FROM CustomsDocument d WHERE d.shipment.vendor.id=:vendorId")
})
public class CustomsDocument {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "shipment_id")
    private Shipment shipment;
    @Enumerated(EnumType.STRING)
    @Column(name = "document_type")
    private DocumentType documentType;
    @Enumerated(EnumType.STRING)
    @Column(name = "clearance_status")
    private ClearanceStatus clearanceStatus;
    @Column(name = "expiration_date")
    private Date expirationDate;

    public CustomsDocument(Shipment shipment, DocumentType documentType, ClearanceStatus clearanceStatus, Date expirationDate) {
        this.shipment = shipment;
        this.documentType = documentType;
        this.clearanceStatus = clearanceStatus;
        this.expirationDate = expirationDate;
    }
}
