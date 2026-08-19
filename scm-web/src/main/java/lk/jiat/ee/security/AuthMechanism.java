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

        if (context.getCallerPrincipal() != null) {
            return context.doNothing();
        }

        if (context.isProtected()) {
            context.redirect(req.getContextPath() + "/login/login.jsp");
            return AuthenticationStatus.SEND_CONTINUE;
        }
        return context.doNothing();
    }

}
