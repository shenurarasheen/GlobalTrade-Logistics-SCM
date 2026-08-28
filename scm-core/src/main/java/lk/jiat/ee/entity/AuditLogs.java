package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigInteger;
import java.util.Date;

@Entity
@Table(name = "audit_logs")
@Getter
@Setter
@NoArgsConstructor
public class AuditLogs {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    private String username;
    @Column(name = "target_class")
    private String targetClass;
    @Column(name = "target_method")
    private String targetMethod;
    @Column(name = "execution_time_ms")
    private BigInteger executionTimeMs;
    private Date timestamp;

    public AuditLogs(String username, String targetClass, String targetMethod, BigInteger executionTimeMs) {
        this.username = username;
        this.targetClass = targetClass;
        this.targetMethod = targetMethod;
        this.executionTimeMs = executionTimeMs;
        this.timestamp = new Date();
    }
}
