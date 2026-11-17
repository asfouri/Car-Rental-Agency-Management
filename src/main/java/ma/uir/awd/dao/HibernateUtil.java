package ma.uir.awd.dao;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;
import org.hibernate.exception.ConstraintViolationException;
import java.util.function.Supplier;

public final class HibernateUtil implements ITransactionDao {
    private static final ThreadLocal<Session> CURRENT = new ThreadLocal<>();
    private static SessionFactory factory;

    public static synchronized void start() {
        if (factory == null) {
            Configuration config = new Configuration().configure();
            override(config, "hibernate.connection.url", "AUTOLOC_DB_URL");
            override(config, "hibernate.connection.username", "AUTOLOC_DB_USER");
            override(config, "hibernate.connection.password", "AUTOLOC_DB_PASSWORD");
            factory = config.buildSessionFactory();
        }
    }

    private static void override(Configuration config, String property, String variable) {
        String value = System.getenv(variable);
        if (value != null) {
            config.setProperty(property, value);
        }
    }

    public static synchronized void stop() {
        if (factory != null) {
            factory.close();
            factory = null;
        }
    }

    static Session session() {
        Session session = CURRENT.get();
        if (session == null) throw new IllegalStateException("DAO called outside a transaction");
        return session;
    }

    @Override
    public <T> T inTransaction(Supplier<T> task) {
        if (CURRENT.get() != null) return task.get();
        start();
        try (Session session = factory.openSession()) {
            var transaction = session.beginTransaction();
            CURRENT.set(session);
            try {
                T result = task.get();
                transaction.commit();
                return result;
            } catch (RuntimeException | Error failure) {
                if (transaction.isActive()) transaction.rollback();
                for (Throwable cause = failure; cause != null; cause = cause.getCause()) {
                    if (cause instanceof ConstraintViolationException) throw new DataConstraintException(failure);
                }
                throw failure;
            } finally {
                CURRENT.remove();
            }
        }
    }
}
