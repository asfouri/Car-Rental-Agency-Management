# AutoLoc · Technical report

## Architecture

AutoLoc deploys as a WAR on Tomcat 9 and uses Java 17, Struts 2, JSP/JSTL, Hibernate 5.6 with `javax.persistence`, and MySQL 8. Struts actions receive form fields through annotated setters, call business interfaces, and expose model data through getters for the JSP views. The business layer validates inputs and permissions and sets transaction boundaries through a DAO interface. The DAOs run parameterized Hibernate queries. Hibernate validates the imported schema when it initializes the session factory.

| Course handout | Application example |
| --- | --- |
| Chapter 1, layering and loose coupling | `Services` assembles the dependencies. `ReservationMetierImpl` receives its DAOs and transaction interface through its constructor. |
| Chapters 2–3, HTTP, sessions and bound parameters | The Struts filter receives requests, Tomcat sets the UTF-8 request encoding, and `AuthInterceptor` checks the server-side session. `VehiculeDaoImpl` binds catalog search values to named parameters. |
| Chapters 4–5, JSP, EL and JSTL | The catalogue JSP reads action properties and displays vehicle cards with JSTL. All Struts result views are under `WEB-INF`. |
| Hibernate handout, Chapter 6 | `hibernate.cfg.xml` maps the entities. A shared session factory opens one session per transaction, and a return updates the vehicle and creates the invoice in that transaction. |
| Chapter 8, Struts MVC2 | `struts.xml` maps URLs and results. The parameter and conversion interceptors bind action setters and report invalid numeric input. The Servlet 3.1 descriptor follows the Struts lab. |

```mermaid
classDiagram
    direction LR
    class ReservationClientAction
    class PickupAction
    class ReturnAction
    class IReservationMetier {
        <<interface>>
        +book()
        +cancel()
    }
    class ILocationMetier {
        <<interface>>
        +pickup()
        +returnVehicle()
    }
    class ReservationMetierImpl
    class LocationMetierImpl
    class IReservationDao {
        <<interface>>
        +overlaps()
        +save()
    }
    class IVehiculeDao {
        <<interface>>
        +find()
    }
    class ILocationDao {
        <<interface>>
        +find()
        +save()
    }
    class IFactureDao {
        <<interface>>
        +save()
    }
    class ReservationDaoImpl
    class VehiculeDaoImpl
    class LocationDaoImpl
    class FactureDaoImpl
    class Reservation
    class Vehicle
    class Rental
    class Invoice

    ReservationClientAction ..> IReservationMetier
    PickupAction ..> ILocationMetier
    ReturnAction ..> ILocationMetier
    IReservationMetier <|.. ReservationMetierImpl
    ILocationMetier <|.. LocationMetierImpl
    ReservationMetierImpl ..> IReservationDao
    ReservationMetierImpl ..> IVehiculeDao
    LocationMetierImpl ..> IVehiculeDao
    LocationMetierImpl ..> IReservationDao
    LocationMetierImpl ..> ILocationDao
    LocationMetierImpl ..> IFactureDao
    IReservationDao <|.. ReservationDaoImpl
    IVehiculeDao <|.. VehiculeDaoImpl
    ILocationDao <|.. LocationDaoImpl
    IFactureDao <|.. FactureDaoImpl
    ReservationDaoImpl ..> Reservation
    VehiculeDaoImpl ..> Vehicle
    LocationDaoImpl ..> Rental
    FactureDaoImpl ..> Invoice
```

The same layering applies to user accounts, fleet and maintenance, categories, equipment, settings and reporting. The authorization interceptor checks the session, role and CSRF token before processing writes. The business services also enforce role and record ownership. Passwords are stored as BCrypt hashes, and successful sign-in creates a fresh session.

## Database

The SQL schema in [db/car_rental_schema.sql](../db/car_rental_schema.sql) defines the full schema and constraints. The central relationships are mapped as follows.

```mermaid
erDiagram
    USERS }o--o{ ROLES : "user_roles"
    USERS ||--o| CUSTOMER_PROFILES : has
    USERS ||--o{ RESERVATIONS : books
    VEHICLE_CATEGORIES ||--o{ VEHICLES : classifies
    VEHICLES ||--o{ MAINTENANCE_RECORDS : has
    VEHICLES ||--o{ RESERVATIONS : booked_in
    RESERVATIONS ||--o{ RESERVATION_EQUIPMENT : includes
    EQUIPMENT ||--o{ RESERVATION_EQUIPMENT : selected_as
    RESERVATIONS ||--o| RENTALS : becomes
    VEHICLE_CATEGORIES ||--o{ RENTALS : "snapshot at pickup"
    USERS ||--o{ RENTALS : "pickup agent"
    USERS o|--o{ RENTALS : "return agent"
    RENTALS ||--o| INVOICES : billed_by
    USERS o|--o{ APP_SETTINGS : updates
    USERS ||--o{ ML_TRAINING_RUNS : triggers
    ML_TRAINING_RUNS ||--o{ ML_FORECASTS : produces
    VEHICLE_CATEGORIES ||--o{ ML_FORECASTS : groups
```

User and role use a direct Hibernate many-to-many association. Reservation equipment uses an association entity with a composite key to store quantity and the booked price. The vehicle daily rate is also copied at booking. Rental category snapshots preserve historical reporting when a vehicle is reclassified.

## Rental lifecycle

1. The customer books an available vehicle over a half-open date range. Maintenance vehicles and overlapping bookings are rejected. A vehicle with an overdue active rental (still out after its planned return day) is held out of new bookings until it is returned. When the chosen copy is taken, the booking page suggests the cheapest identical copy (same brand, model and category) that is free on the same dates.
2. The agent records pickup mileage and fuel. The reservation becomes `PICKED_UP`, the rental becomes `ACTIVE` and the vehicle becomes `RENTED`.
3. On return, which any agent or the administrator can record, mileage and fuel are recorded, the reservation and rental are closed, and the vehicle becomes available. These updates and invoice creation are committed together.
4. Billing multiplies the booked prices by the planned rental days, adds a percentage of the booked vehicle rate for each overdue calendar day, then applies VAT to the subtotal. Rates and totals are copied to the invoice. Percentages are rounded to two decimal places with half-up rounding.

Vehicle-row locks serialize booking, pickup, return, and fleet state changes for one vehicle. The database also permits only one rental per reservation and one invoice per rental.

## Demonstration history

The base seed supplies five categories, sixty vehicles, three equipment types, and demo accounts. The history seed generates 106 completed weeks of linked reservations, rentals, and invoices. It gives SUVs a summer peak and utility vehicles a November–December peak. Most pickups occur Thursday through Saturday, and the saloon segments draw from a pool of frequent customers. Some rentals include optional equipment or are returned late. Pickup times and category snapshots feed the ML DAO.

## Machine learning

- **Task:** weekly demand forecasting (regression): the number of pick-ups per active vehicle category for each of the next four weeks.
- **Placement:** `PredictionMetierImpl` behind `IPredictionMetier` in the business layer; training data is read through `IMlDao`.
- **Model:** Weka `LinearRegression`, one model per category.
- **Features:** week trend, season (sine and cosine of the week of the year), and lags of 1, 4 and 52 weeks.
- **Split:** chronological. The first 52 weeks only feed the yearly lag; of the remaining weeks, the first 44 per category train the model and the last 10 test it (220 training rows, 50 test rows with five categories). The model is then refitted on all weeks to forecast.
- **Metrics on the held-out weeks:** MAE 0.28 against 0.54 for the baseline, RMSE 0.44 against 0.91. The baseline is the same week last year, or the four-week moving average when less than a year of history exists.
- **Persistence:** each run and its forecasts are stored in `ml_training_runs` and `ml_forecasts`; the administrator retrains from the ML page. At least 16 weeks of history are required.
- **Saved model:** each category's final model is serialized with Weka's `SerializationHelper`, together with its dataset header, first week and lag setting, into one file per category (`AUTOLOC_MODEL_DIR`, or `autoloc-models` under Tomcat's base folder; the folder is created automatically and recorded in `model_file_path`). The stored forecasts come from the reloaded files, and **Actualiser les prévisions** reloads them to forecast from the newest complete weeks without retraining.
