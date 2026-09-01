package lk.jiat.ee.rest;

import jakarta.inject.Inject;
import jakarta.security.enterprise.AuthenticationStatus;
import jakarta.security.enterprise.SecurityContext;
import jakarta.security.enterprise.authentication.mechanism.http.AuthenticationParameters;
import jakarta.security.enterprise.credential.UsernamePasswordCredential;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.Context;
import jakarta.ws.rs.core.MediaType;

import java.io.IOException;

@Path("/auth")
@Consumes(MediaType.APPLICATION_FORM_URLENCODED)
public class Auth {

    public record LoginRequest(@FormParam("username") String username, @FormParam("password") String password) {
    }

    @Inject
    private SecurityContext securityContext;

    @POST
    @Path("/login")
    public void login(@Context HttpServletRequest req,
                      @Context HttpServletResponse res,
                      @FormParam("username") String username,
                      @FormParam("password") String password,
                      @QueryParam("portal") String portal) throws IOException {

        try {
            req.logout();
        } catch (Exception ignored) {
        }

        HttpSession oldSession = req.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }

        String portalUrl = switch (portal) {
            case "logistics" -> "/dashboard/logistic/logistics-dashboard.jsp";
            case "custom" -> "/dashboard/custom/custom-dashboard.jsp";
            case "warehouse" -> "/dashboard/warehouse/warehouse-dashboard.jsp";
            case "vendor" -> "/dashboard/vendor/vendor-dashboard.jsp";
            default -> "/index.jsp";
        };

        AuthenticationParameters parameters =
                AuthenticationParameters
                        .withParams()
                        .credential(new UsernamePasswordCredential(username, password));

        AuthenticationStatus status = securityContext.authenticate(req, res, parameters);
        if (status == AuthenticationStatus.SUCCESS) {
            res.sendRedirect(req.getContextPath() + portalUrl);
            return;
        } else {
            res.sendRedirect(req.getContextPath() + "/login/login.jsp");
            return;
        }
    }
}
