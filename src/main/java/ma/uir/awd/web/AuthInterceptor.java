package ma.uir.awd.web;

import ma.uir.awd.metier.Compte;
import org.apache.struts2.ActionInvocation;
import org.apache.struts2.interceptor.AbstractInterceptor;
import javax.servlet.http.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Set;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

public class AuthInterceptor extends AbstractInterceptor {
    private static final Logger LOG = Logger.getLogger(AuthInterceptor.class.getName());
    private static final Set<String> WRITES = Set.of(
            "login-submit", "register-submit", "logout", "client-book", "client-cancel", "admin-ml-train", "admin-ml-refresh",
            "agent-reservation-cancel", "agent-pickup-save", "agent-return-save", "agent-vehicle-save", "agent-vehicle-delete",
            "agent-maintenance-save", "admin-user-save", "admin-user-delete", "admin-category-save",
            "admin-category-delete", "admin-settings-save", "admin-equipment-save", "admin-equipment-delete",
            "admin-equipment-restore");

    @Override
    public String intercept(ActionInvocation invocation) throws Exception {
        try {
            return authorize(invocation);
        } catch (Exception failure) {
            LOG.log(Level.SEVERE, "AutoLoc request failed: " + invocation.getProxy().getActionName(), failure);
            HttpServletResponse response = invocation.getInvocationContext().getServletResponse();
            if (response.isCommitted()) throw failure;
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return "failure";
        }
    }

    private String authorize(ActionInvocation invocation) throws Exception {
        String route = invocation.getProxy().getActionName();
        HttpServletRequest request = invocation.getInvocationContext().getServletRequest();
        HttpServletResponse response = invocation.getInvocationContext().getServletResponse();
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Frame-Options", "DENY");
        boolean write = WRITES.contains(route);
        String method = request.getMethod();
        if (write ? !"POST".equals(method) : !Set.of("GET", "HEAD").contains(method)) {
            response.setHeader("Allow", write ? "POST" : "GET, HEAD");
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return null;
        }

        HttpSession session = request.getSession(false);
        Compte account = session == null ? null : (Compte) session.getAttribute("account");
        if (account != null) {
            account = Services.AUTH.account(account.id());
            if (account == null) {
                session.invalidate();
                session = null;
            } else {
                session.setAttribute("account", account);
            }
        }

        boolean adminRoute = route.startsWith("admin-");
        boolean agentRoute = route.startsWith("agent-");
        boolean customerRoute = route.startsWith("client-");
        boolean privateRoute = adminRoute || agentRoute || customerRoute || route.equals("invoice");
        if (account == null && privateRoute) return "login";
        if (account != null && ((adminRoute && !account.isAdmin())
                || (agentRoute && !(account.isAdmin() || account.isAgent()))
                || (customerRoute && !account.isCustomer()))) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return "denied";
        }

        if ("photo".equals(route)) return invocation.invoke();
        if (session == null) {
            if (write) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return null;
            }
            session = request.getSession();
        }
        String token = (String) session.getAttribute("csrf");
        if (write) {
            String submitted = request.getParameter("_csrf");
            if (token == null || submitted == null || !MessageDigest.isEqual(
                    token.getBytes(StandardCharsets.UTF_8), submitted.getBytes(StandardCharsets.UTF_8))) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return null;
            }
        } else if (token == null) {
            token = UUID.randomUUID().toString();
            session.setAttribute("csrf", token);
        }
        request.setAttribute("csrf", token);
        Object flash = session.getAttribute("flash");
        if (flash != null) {
            request.setAttribute("notice", flash);
            session.removeAttribute("flash");
        }
        return invocation.invoke();
    }
}
