package lk.jiat.ee.security;

import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import jakarta.security.enterprise.AuthenticationException;
import jakarta.security.enterprise.AuthenticationStatus;
import jakarta.security.enterprise.authentication.mechanism.http.AuthenticationParameters;
import jakarta.security.enterprise.authentication.mechanism.http.AutoApplySession;
import jakarta.security.enterprise.authentication.mechanism.http.HttpAuthenticationMechanism;
import jakarta.security.enterprise.authentication.mechanism.http.HttpMessageContext;
import jakarta.security.enterprise.identitystore.CredentialValidationResult;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@ApplicationScoped
@AutoApplySession
public class AuthMechanism implements HttpAuthenticationMechanism {

    @Inject
    private AppIdentityStore appIdentityStore;

    @Override
    public AuthenticationStatus validateRequest(HttpServletRequest req, HttpServletResponse res, HttpMessageContext context) throws AuthenticationException {
        AuthenticationParameters authParams = context.getAuthParameters();
        if (authParams.getCredential() != null) {
            CredentialValidationResult result = appIdentityStore.validate(authParams.getCredential());
            if (result.getStatus() == CredentialValidationResult.Status.VALID) {
                return context.notifyContainerAboutLogin(result);
            } else {
                return AuthenticationStatus.SEND_FAILURE;
            }
        }

//        String uri = req.getRequestURI();
//        if (uri.endsWith("/login/login.jsp") ||
//        uri.endsWith("/index.jsp") ||
//        uri.endsWith("/login/403-error.jsp") ||
//        uri.endsWith("/login/401-error.jsp") ||
//        uri.endsWith("/404-error.jsp")) {
//            return context.doNothing();
//        }
//
//        if (context.getCallerPrincipal() == null) {
//            if (isProtectedUri(uri)) {
//                context.redirect(req.getContextPath() + "/login/login.jsp");
//                return AuthenticationStatus.SEND_CONTINUE;
//            }
//            return context.doNothing();
//        }
//
//        if (uri.contains("/dashboard/logistics-dashboard.jsp") && !req.isUserInRole("LOGISTIC_COORDINATOR")) {
//            try {
//                res.sendError(HttpServletResponse.SC_FORBIDDEN, "Access Denied");
//                return AuthenticationStatus.SEND_FAILURE;
//            }catch (IOException e){}
//        }

        if (context.isProtected()) {
            context.redirect(req.getContextPath() + "/login/login.jsp");
            return AuthenticationStatus.SEND_CONTINUE;
        }
        return context.doNothing();
    }

    private boolean isProtectedUri(String uri) {
        return uri.contains("/dashboard") || uri.contains("/api");
    }
}
