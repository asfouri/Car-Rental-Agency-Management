package ma.uir.awd.web;

import ma.uir.awd.dao.HibernateUtil;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;

public class ApplicationListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent event) {
        // Hibernate opens the shared session factory at the first database request.
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) { HibernateUtil.stop(); }
}
