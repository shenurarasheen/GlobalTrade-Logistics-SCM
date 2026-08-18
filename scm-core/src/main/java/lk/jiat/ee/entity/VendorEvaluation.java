package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "vendor_evaluations")
@Getter
@Setter
@NoArgsConstructor
public class VendorEvaluation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @JoinColumn(name = "vendor_id")
    @ManyToOne(fetch = FetchType.EAGER)
    private Vendor vendor;
    @Column(name = "on_time_delivery_rate")
    private double onTimeDeliveryRate;
    @Column(name = "quality_compliance_score")
    private double qualityComplianceScore;
    @Column(name = "evaluated_at")
    private Instant evaluatedAt;
}
