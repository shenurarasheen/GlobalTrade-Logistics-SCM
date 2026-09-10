package lk.jiat.ee.timer;

import jakarta.ejb.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.entity.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.List;

@Stateless
@Startup
public class VendorEvaluationTimerService {

    @PersistenceContext
    private EntityManager em;

    @Schedule(dayOfMonth = "1", hour = "0", minute = "0", second = "0", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void runMonthlyVendorEvaluations() {
        System.out.println("[TIMER] Starting automated vendor performance evaluation...");

        List<Vendor> vendors = em.createNamedQuery("Vendor.getAllVendors", Vendor.class).getResultList();

        for (Vendor vendor : vendors) {
            evaluateVendor(vendor);
        }

        System.out.println("[TIMER] Completed evaluations for " + vendors.size() + " vendors.");
    }

    private void evaluateVendor(Vendor vendor) {
        List<Shipment> shipments = em.createQuery(
                        "SELECT s FROM Shipment s WHERE s.vendor.id = :vendorId AND s.estimateDelivery IS NOT NULL",
                        Shipment.class)
                .setParameter("vendorId", vendor.getId())
                .getResultList();

        double onTimeRate = 100.0;
        if (!shipments.isEmpty()) {
            long onTimeCount = shipments.stream()
                    .filter(s -> s.getLastUpdated() != null && !s.getLastUpdated().after(s.getEstimateDelivery()))
                    .count();
            onTimeRate = ((double) onTimeCount / shipments.size()) * 100.0;
        }

        List<CustomsDocument> documents = em.createNamedQuery("CustomsDocument.findVendorDocs", CustomsDocument.class)
                .setParameter("vendorId", vendor.getId())
                .getResultList();

        double qualityScore = 100.0;
        if (!documents.isEmpty()) {
            long approvedCount = documents.stream()
                    .filter(d -> d.getClearanceStatus() == ClearanceStatus.APPROVED)
                    .count();
            qualityScore = ((double) approvedCount / documents.size()) * 100.0;
        }

        BigDecimal bdOnTime = BigDecimal.valueOf(onTimeRate).setScale(2, RoundingMode.HALF_UP);
        BigDecimal bdQuality = BigDecimal.valueOf(qualityScore).setScale(2, RoundingMode.HALF_UP);

        VendorEvaluation evaluation = new VendorEvaluation();
        evaluation.setVendor(vendor);
        evaluation.setOnTimeDeliveryRate(bdOnTime);
        evaluation.setQualityComplianceScore(bdQuality);
        evaluation.setEvaluatedAt(new Date());
        em.persist(evaluation);

        double weightedScore = ((onTimeRate * 0.60) + (qualityScore * 0.40)) / 20.0;

        vendor.setRatingScore(weightedScore);
        em.merge(vendor);
    }
}
