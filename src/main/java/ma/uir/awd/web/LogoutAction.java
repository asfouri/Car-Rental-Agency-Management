package ma.uir.awd.web;
import com.opensymphony.xwork2.ActionContext;
import com.opensymphony.xwork2.ActionSupport;
public class LogoutAction extends ActionSupport {
    public String execute() { ActionContext.getContext().getSession().clear(); return SUCCESS; }
}