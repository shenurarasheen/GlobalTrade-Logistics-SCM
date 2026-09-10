package lk.jiat.ee.beans;

import jakarta.annotation.security.DeclareRoles;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.entity.ShipmentStatus;
import lk.jiat.ee.service.ShipmentStatusService;

import java.util.List;

@Stateless
@DeclareRoles({"LOGISTIC_COORDINATOR", "ADMIN"})
public class ShipmentStatusBean implements ShipmentStatusService {

    @PersistenceContext
    private EntityManager em;

    @Override
    public List<ShipmentStatus> getShipmentStatusList() {
        return em.createNamedQuery("ShipmentStatus.getAllStatus", ShipmentStatus.class)
                .getResultList();
    }
}
