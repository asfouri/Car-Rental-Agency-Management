package ma.uir.awd.web.admin;

import ma.uir.awd.metier.BusinessException;
import ma.uir.awd.model.User;
import ma.uir.awd.web.IdentifiedAction;
import ma.uir.awd.web.Services;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

import java.util.List;

public class UserAdminAction extends IdentifiedAction {
    private String firstName;
    private String lastName;
    private String email;
    private String phone;
    private String role;
    private boolean active;
    private String password;
    private Integer page;
    private String search;
    private List<User> users;
    private int pageNumber;
    private long pages;
    private User editUser;

    @StrutsParameter
    public void setFirstName(String firstName) { this.firstName = firstName; }

    @StrutsParameter
    public void setLastName(String lastName) { this.lastName = lastName; }

    @StrutsParameter
    public void setEmail(String email) { this.email = email; }

    @StrutsParameter
    public void setPhone(String phone) { this.phone = phone; }

    @StrutsParameter
    public void setRole(String role) { this.role = role; }

    @StrutsParameter
    public void setActive(boolean active) { this.active = active; }

    @StrutsParameter
    public void setPassword(String password) { this.password = password; }

    @StrutsParameter
    public void setPage(Integer page) { this.page = page; }

    @StrutsParameter
    public void setSearch(String search) { this.search = search; }

    public List<User> getUsers() { return users; }

    public int getPageNumber() { return pageNumber; }

    public long getPages() { return pages; }

    public User getEditUser() { return editUser; }

    @Override
    protected String run() {
        return switch (route()) {
            case "admin-user" -> form();
            case "admin-user-save" -> {
                Services.USERS.save(actor(), optionalId(), firstName, lastName, email,
                        phone, text(role), active, password);
                flash("Utilisateur enregistré.");
                yield "saved";
            }
            case "admin-user-delete" -> {
                Services.USERS.delete(actor(), id());
                flash("Utilisateur supprimé.");
                yield "saved";
            }
            default -> {
                var result = Services.USERS.list(actor(), search, text(role), page == null ? 1 : page);
                users = result.users();
                pageNumber = result.number();
                pages = Math.max(1, (result.total() + 19) / 20);
                yield SUCCESS;
            }
        };
    }

    private String form() {
        Long id = optionalId();
        if (id != null) editUser = Services.USERS.get(actor(), id);
        return INPUT;
    }

    @Override
    protected String onError() {
        if (!"admin-user-save".equals(route())) return "error";
        try {
            return form();
        } catch (BusinessException | NumberFormatException ignored) {
            return "error";
        }
    }
}
