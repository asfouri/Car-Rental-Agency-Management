package ma.uir.awd.web;

import org.apache.struts2.interceptor.parameter.StrutsParameter;

public class RegisterAction extends BaseAction {
    private String firstName;
    private String lastName;
    private String email;
    private String phone;
    private String licence;
    private String password;
    private String confirmation;

    @StrutsParameter
    public void setFirstName(String firstName) { this.firstName = firstName; }

    @StrutsParameter
    public void setLastName(String lastName) { this.lastName = lastName; }

    @StrutsParameter
    public void setEmail(String email) { this.email = email; }

    @StrutsParameter
    public void setPhone(String phone) { this.phone = phone; }

    @StrutsParameter
    public void setLicence(String licence) { this.licence = licence; }

    @StrutsParameter
    public void setPassword(String password) { this.password = password; }

    @StrutsParameter
    public void setConfirmation(String confirmation) { this.confirmation = confirmation; }
    @Override
    protected String run() {
        if ("register".equals(route())) return INPUT;
        Services.AUTH.register(firstName, lastName, email, phone,
                licence, password, confirmation);
        flash("Compte créé. Vous pouvez vous connecter.");
        return SUCCESS;
    }

    @Override
    protected String onError() { return INPUT; }
}
