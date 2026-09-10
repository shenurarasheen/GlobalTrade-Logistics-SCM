package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "vendor_evaluations")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "VendorEvaluation.findByVendorId", query = "SELECT ve FROM VendorEvaluation ve WHERE ve.vendor.id=:vendorId")
})
public class VendorEvaluation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @JoinColumn(name = "vendor_id")
    @ManyToOne(fetch = FetchType.EAGER)
    private Vendor vendor;
    @Column(name = "on_time_delivery_rate")
    private BigDecimal onTimeDeliveryRate;
    @Column(name = "quality_compliance_score")
    private BigDecimal qualityComplianceScore;
    @Column(name = "evaluated_at")
    private Date evaluatedAt;
}
