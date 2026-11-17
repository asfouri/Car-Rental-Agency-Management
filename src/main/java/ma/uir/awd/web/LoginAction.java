package ma.uir.awd.web;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.metier.Compte;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

public class LoginAction extends BaseAction {
    private String email;
    private String password;

    @StrutsParameter
    public void setEmail(String email) { this.email = email; }

    @StrutsParameter
    public void setPassword(String password) { this.password = password; }
    @Override
    protected String run() {
        if ("login".equals(route())) return INPUT;
        Compte account;
        try {
            account = Services.AUTH.login(email, password);
        } catch (BusinessException ex) {
            throw new BusinessException("Email ou mot de passe incorrect.");
        }
        if (!account.isAdmin() && !account.isAgent() && !account.isCustomer()) {
            throw new BusinessException("Aucun rôle ne permet d’ouvrir une session.");
        }
        request().getSession().invalidate();
        request().getSession(true).setAttribute("account", account);
        if (account.isAdmin()) return "admin";
        if (account.isAgent()) return "agent";
        return SUCCESS;
    }

    @Override
    protected String onError() { return INPUT; }
}
