package ma.uir.awd.web;

public class LogoutAction extends BaseAction {
    @Override
    protected String run() {
        request().getSession().invalidate();
        return SUCCESS;
    }
}
