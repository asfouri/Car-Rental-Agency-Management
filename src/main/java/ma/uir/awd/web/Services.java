package ma.uir.awd.web;

import ma.uir.awd.dao.*;
import ma.uir.awd.metier.*;

public final class Services {
    private static final ITransactionDao TRANSACTIONS = new HibernateUtil();
    private static final IUserDao USER_DAO = new UserDaoImpl();
    private static final ICategorieDao CATEGORY_DAO = new CategorieDaoImpl();
    private static final IVehiculeDao VEHICLE_DAO = new VehiculeDaoImpl();
    private static final IEquipementDao EQUIPMENT_DAO = new EquipementDaoImpl();
    private static final IReservationDao RESERVATION_DAO = new ReservationDaoImpl();
    private static final ILocationDao RENTAL_DAO = new LocationDaoImpl();
    private static final IFactureDao INVOICE_DAO = new FactureDaoImpl();
    private static final IParametreDao SETTINGS_DAO = new ParametreDaoImpl();
    private static final IMaintenanceDao MAINTENANCE_DAO = new MaintenanceDaoImpl();
    private static final IMlDao ML_DAO = new MlDaoImpl();

    public static final IAuthMetier AUTH = new AuthMetierImpl(TRANSACTIONS, USER_DAO);
    public static final IUserMetier USERS = new UserMetierImpl(TRANSACTIONS, USER_DAO, RESERVATION_DAO);
    public static final ICategorieMetier CATEGORIES = new CategorieMetierImpl(TRANSACTIONS, CATEGORY_DAO, USER_DAO);
    public static final IVehiculeMetier VEHICLES = new VehiculeMetierImpl(TRANSACTIONS, VEHICLE_DAO,
            CATEGORY_DAO, USER_DAO, RESERVATION_DAO, RENTAL_DAO);
    public static final IEquipementMetier EQUIPMENT = new EquipementMetierImpl(TRANSACTIONS, EQUIPMENT_DAO, USER_DAO);
    public static final IReservationMetier RESERVATIONS = new ReservationMetierImpl(TRANSACTIONS, RESERVATION_DAO,
            VEHICLE_DAO, EQUIPMENT_DAO, RENTAL_DAO, USER_DAO);
    public static final ILocationMetier RENTALS = new LocationMetierImpl(TRANSACTIONS, VEHICLE_DAO, RESERVATION_DAO,
            USER_DAO, RENTAL_DAO, INVOICE_DAO, SETTINGS_DAO);
    public static final IFactureMetier INVOICES = new FactureMetierImpl(TRANSACTIONS, INVOICE_DAO, USER_DAO);
    public static final IParametreMetier SETTINGS = new ParametreMetierImpl(TRANSACTIONS, SETTINGS_DAO, USER_DAO);
    public static final IMaintenanceMetier MAINTENANCE = new MaintenanceMetierImpl(TRANSACTIONS, MAINTENANCE_DAO,
            VEHICLE_DAO, USER_DAO);
    public static final IStatsMetier STATS = new StatsMetierImpl(TRANSACTIONS, INVOICE_DAO, RENTAL_DAO, VEHICLE_DAO,
            RESERVATION_DAO, USER_DAO, SETTINGS_DAO);
    public static final IPredictionMetier PREDICTIONS = new PredictionMetierImpl(TRANSACTIONS, ML_DAO, USER_DAO);
    public static final IRecommendationMetier RECOMMENDATIONS = new RecommendationMetierImpl(TRANSACTIONS,
            VEHICLES, RESERVATION_DAO, RENTAL_DAO, USER_DAO);

    private Services() {}
}
