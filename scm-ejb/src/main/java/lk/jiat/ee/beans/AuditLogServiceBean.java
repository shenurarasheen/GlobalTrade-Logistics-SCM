package lk.jiat.ee.beans;

import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.entity.AuditLogs;

import java.math.BigInteger;

@Stateless
public class AuditLogServiceBean {

    @PersistenceContext
    private EntityManager em;

    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void log(String username, String targetClass, String targetMethod, BigInteger executionTimeMs) {
        AuditLogs log = new AuditLogs(
                username,
                targetClass,
                targetMethod,
                executionTimeMs
        );
        em.persist(log);
    }
}
