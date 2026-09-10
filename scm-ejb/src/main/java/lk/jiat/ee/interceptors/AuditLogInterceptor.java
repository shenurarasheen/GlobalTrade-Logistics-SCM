package lk.jiat.ee.interceptors;

import jakarta.annotation.Priority;
import jakarta.annotation.Resource;
import jakarta.ejb.SessionContext;
import jakarta.inject.Inject;
import jakarta.interceptor.AroundInvoke;
import jakarta.interceptor.Interceptor;
import jakarta.interceptor.InvocationContext;
import lk.jiat.ee.beans.AuditLogServiceBean;

import java.math.BigInteger;

@AuditLog
@Interceptor
@Priority(Interceptor.Priority.APPLICATION)
public class AuditLogInterceptor {
    @Resource
    private SessionContext sessionContext;

    @Inject
    private AuditLogServiceBean auditLogService;

    @AroundInvoke
    public Object logInvocation(InvocationContext context) throws Exception {
        long startTime = System.currentTimeMillis();

        String username = "ANONYMOUS";
        try {
            if (sessionContext != null && sessionContext.getCallerPrincipal() != null) {
                username = sessionContext.getCallerPrincipal().getName();
            }
        } catch (Exception ignored) {
        }

        String targetClass = context.getTarget().getClass().getSimpleName();
        String targetMethod = context.getMethod().getName();

        try {
            return context.proceed();
        } finally {
            long executionTimeMs = System.currentTimeMillis() - startTime;
            try {
                auditLogService.log(username, targetClass, targetMethod, BigInteger.valueOf(executionTimeMs));
            } catch (Exception e) {
                System.err.println("Failed to write audit log: " + e.getMessage());
            }
        }
    }
}
