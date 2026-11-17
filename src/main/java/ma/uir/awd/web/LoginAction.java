package ma.uir.awd.web;
import com.opensymphony.xwork2.ActionContext;
import com.opensymphony.xwork2.ActionSupport;
import ma.uir.awd.model.User;
public class LoginAction extends ActionSupport {
    private String email, password, errorMessage;
    public String execute() {
        if ("admin@autoloc.ma".equals(email) && "1234".equals(password)) {
            User u = new User(); u.setPrenom("Admin"); u.setNom("AutoLoc"); u.setRole("ADMIN"); u.setEmail(email);
            ActionContext.getContext().getSession().put("user", u);
            return SUCCESS;
        } else if ("agent@autoloc.ma".equals(email) && "1234".equals(password)) {
            User u = new User(); u.setPrenom("Agent"); u.setNom("AutoLoc"); u.setRole("AGENT"); u.setEmail(email);
            ActionContext.getContext().getSession().put("user", u);
            return SUCCESS;
        } else if ("client@autoloc.ma".equals(email) && "1234".equals(password)) {
            User u = new User(); u.setPrenom("Jean"); u.setNom("Client"); u.setRole("CLIENT"); u.setEmail(email);
            ActionContext.getContext().getSession().put("user", u);
            return SUCCESS;
        }
        errorMessage = "Identifiants incorrects.";
        return INPUT;
    }
    public String getEmail() { return email; } public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; } public void setPassword(String password) { this.password = password; }
    public String getErrorMessage() { return errorMessage; }
}