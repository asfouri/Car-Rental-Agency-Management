package ma.uir.awd.dao;

import ma.uir.awd.model.*;

import static ma.uir.awd.dao.HibernateUtil.session;

public class ParametreDaoImpl implements IParametreDao {
    public AppSetting current() { return session().find(AppSetting.class, (byte) 1); }
}
