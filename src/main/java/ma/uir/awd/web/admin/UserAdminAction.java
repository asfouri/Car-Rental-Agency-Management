package ma.uir.awd.web.admin;
import com.opensymphony.xwork2.ActionSupport;
import ma.uir.awd.model.User;
import java.util.ArrayList;
import java.util.List;
public class UserAdminAction extends ActionSupport {
    private List<User> utilisateurs = new ArrayList<>();
    public String list() {
        User u1 = new User(); u1.setNom("Dupont"); u1.setPrenom("Jean"); u1.setEmail("jean@mail.com"); u1.setRole("CLIENT");
        User u2 = new User(); u2.setNom("Martin"); u2.setPrenom("Sophie"); u2.setEmail("sophie@mail.com"); u2.setRole("AGENT");
        utilisateurs.add(u1); utilisateurs.add(u2);
        return SUCCESS;
    }
    public List<User> getUtilisateurs() { return utilisateurs; }
}