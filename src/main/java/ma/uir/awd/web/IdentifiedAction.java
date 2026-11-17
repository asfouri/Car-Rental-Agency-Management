package ma.uir.awd.web;

import ma.uir.awd.metier.BusinessException;
import org.apache.struts2.interceptor.parameter.StrutsParameter;

public abstract class IdentifiedAction extends BaseAction {
    private Long id;

    @StrutsParameter
    public void setId(Long id) { this.id = id; }

    protected Long optionalId() { return positiveId(id); }

    protected Long id() {
        Long value = optionalId();
        if (value == null) throw new BusinessException("Référence obligatoire.");
        return value;
    }
}
