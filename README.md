# AutoLoc — Car Rental Agency Management

AutoLoc is a Java EE web application for a car rental agency. It covers the whole rental cycle — fleet, online booking, pick-up, return and automatic invoicing — and adds a machine-learning component that forecasts weekly demand per vehicle category from the agency's own rental history.

Semester project · Advanced Web Development (JEE) · 4th year · Université Internationale de Rabat · supervised by Pr. Noufal SAAD.

![Home page](docs/images/01-home.jpg)

## Contents

- [Features by role](#features-by-role)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
- [UML diagrams and database](#uml-diagrams-and-database)
- [Business rules](#business-rules)
- [Machine-learning component](#machine-learning-component)
- [Technologies](#technologies)
- [Run locally](#run-locally)
- [Demo accounts](#demo-accounts)

## Features by role

| Role | What they can do |
| --- | --- |
| **Visitor** | Browse the catalogue, filter by category, fuel, gearbox, price and availability dates, view a vehicle, create an account |
| **Customer** | Book a vehicle with optional equipment (GPS, child seat, extra driver), cancel a booking, see recommended vehicles, view their reservations and print their invoices |
| **Agent** | Day dashboard, turn a reservation into a rental at pick-up (mileage, fuel), record the return of any rental in progress, manage the fleet and the maintenance log, consult the history of the rentals they handled |
| **Administrator** | Everything an agent can do, plus users and roles, vehicle categories, equipment, VAT and late-fee settings, revenue dashboard (per month and per category), and the ML page (retraining and metrics) |

## Screenshots

### Customer

| Catalogue with filters and recommendations | Booking form with optional equipment |
| --- | --- |
| ![Catalogue](docs/images/02-catalogue.jpg) | ![Booking form](docs/images/03-booking-form.jpg) |

| Booking refused, with a free identical car suggested | Invoice (rental, equipment, late fee, VAT) |
| --- | --- |
| ![Refused booking with suggestion](docs/images/04-refused-with-suggestion.jpg) | ![Invoice](docs/images/05-invoice.png) |

### Agent

| Agent dashboard (late return highlighted) | Rentals in progress |
| --- | --- |
| ![Agent dashboard](docs/images/06-agent-dashboard.png) | ![Rentals in progress](docs/images/07-agent-rentals-late.png) |

**Fleet with status colours** — available (green), rented (amber), under maintenance (red):

![Fleet](docs/images/08-fleet-status.png)

### Administrator

| Revenue dashboard | User management |
| --- | --- |
| ![Admin dashboard](docs/images/09-admin-dashboard.png) | ![Users](docs/images/10-admin-users.png) |

**Demand forecast** — model error compared with the baseline, and the forecasts, labelled as predictions:

![ML forecast](docs/images/11-ml-forecast.png)

## Architecture

Layered MVC2 architecture. Each layer depends only on the interfaces of the layer below it.

| Layer | Package | Role |
| --- | --- | --- |
| Web | `ma.uir.awd.web` + JSP | Struts 2 actions receive requests and call business interfaces; JSP views use JSTL and EL only (no scriptlets) |
| Business | `ma.uir.awd.metier` | Agency rules: validation, conflict detection, invoice computation, access rights, transactions, machine learning |
| Data access | `ma.uir.awd.dao` | Hibernate DAOs with parameterised HQL queries |
| Model | `ma.uir.awd.model` | 14 Hibernate entities |

Naming follows the course conventions: `IVehiculeDao` / `VehiculeDaoImpl`, `IReservationMetier` / `ReservationMetierImpl`, and so on. The `Services` class builds every DAO and service once and injects the DAOs through constructors.

Request example — a customer books a car:

1. The form is posted to the Struts action `client-book`.
2. `AuthInterceptor` checks the session, the `CUSTOMER` role and the CSRF token.
3. The action calls `IReservationMetier.book(...)`.
4. The business service validates the dates and options, locks the vehicle row and asks `IReservationDao` whether the car is free.
5. The reservation is saved in one transaction, and the JSP shows the result.

## UML diagrams and database

**Use case diagram**

![Use case diagram](docs/images/use-case-diagram.png)

**Entities** — includes one-to-many / many-to-one associations (category → vehicles, reservation → equipment lines) and many-to-many associations (users ↔ roles, reservations ↔ equipment through `ReservationEquipment`):

![Class diagram of the entities](docs/images/class-diagram-entities.png)

**DAO layer**

![Class diagram of the DAO layer](docs/images/class-diagram-dao.png)

**Business layer**

![Class diagram of the business layer](docs/images/class-diagram-business.png)

**Database schema** — 15 tables, created by [`db/car_rental_schema.sql`](db/car_rental_schema.sql):

![Database schema](docs/images/database-schema.png)

## Business rules

All of these rules live in the business layer (`ma.uir.awd.metier`).

- **Conflict detection.** A booking is refused if the vehicle is already booked or rented on any day of the requested period (half-open interval `[pick-up, return)`), if it is under maintenance, or if it is still out after its planned return day. When the chosen car is taken, the page suggests the cheapest identical car (same model and category) that is free on the same dates.
- **Late rentals.** A rental is late only after its planned return day. The dashboards, the invoice and the booking check all use this rule.
- **Pick-up and return.** Any agent or the administrator can record the return of any rental in progress. Each agent's history lists the rentals they handed over or took back.
- **Vehicle status.** Available → rented at pick-up → available at return, all automatic. Only maintenance is set by hand.
- **Invoice.** Computed automatically at return:
  `rental days × daily rate` + `equipment daily price × quantity × rental days` + `late days × daily rate × late-fee rate (50 %)`, then VAT (20 %) on the subtotal. Prices and rates are copied onto the reservation and the invoice, so later price changes never alter old invoices.

## Machine-learning component

- **Task:** demand forecasting (regression) — the number of rentals per vehicle category for each of the next 4 weeks, to help plan the fleet.
- **Where:** `PredictionMetierImpl` in the business layer, behind the `IPredictionMetier` interface. Training data is read from the database through `IMlDao`. There is no ML code in actions or JSPs.
- **Model:** Weka `LinearRegression`, one model per category.
- **Features:** week trend, season (sine and cosine of the week of the year), rentals the previous week, 4 weeks before, and the same week last year.
- **Evaluation:** chronological split. The first 52 weeks are only used for the yearly lag, then 44 weeks per category for training and the last 10 for testing (220 training rows and 50 test rows).
- **Results on the test weeks:**

  | Metric | Model | Baseline (same week last year) |
  | --- | --- | --- |
  | MAE | 0.28 | 0.54 |
  | RMSE | 0.44 | 0.91 |

- **Retraining:** the administrator clicks **Entraîner et prévoir**. Each run and its forecasts are stored in `ml_training_runs` and `ml_forecasts`, and the page shows the latest metrics and the run history.
- **Model persistence:** each category's trained model is saved with Weka's `SerializationHelper` (one `.model` file per category, in `AUTOLOC_MODEL_DIR` or `autoloc-models` under Tomcat's base folder by default; the folder is recorded in `model_file_path`). The forecasts are computed from the reloaded files. **Actualiser les prévisions** reloads the saved models and forecasts from the latest weeks without retraining.

The seeding script [`db/seed.sql`](db/seed.sql) provides 1,737 rentals over 106 weeks with deliberate patterns: a summer peak for SUVs, a year-end peak for vans, mostly Thursday-to-Saturday departures, regular customers and occasional late returns.

## Technologies

Java 17 · Struts 2 (6.12) · Hibernate 5.6 · MySQL / MariaDB · Apache Tomcat 9 · Maven · JSP, JSTL and EL · Weka 3.8.6 · jBCrypt (BCrypt password hashing).

Security: BCrypt password hashes, session-based authentication with a new session at login, role checks on every page, a CSRF token on every form that changes data, POST-only write actions, server-side validation of every form, and parameterised queries.

## Run locally

1. Create the database by importing [`db/car_rental_schema.sql`](db/car_rental_schema.sql) into MySQL or MariaDB. It creates `car_rental_agency`.
2. Import [`db/seed.sql`](db/seed.sql) for the demo catalogue, accounts, maintenance records and rental history.
3. Build the application:

   ```
   mvn package
   ```

4. Copy `target/CarRental.war` into Tomcat 9's `webapps` folder, start Tomcat, and open `http://localhost:8080/CarRental/`.

The default connection is `jdbc:mysql://localhost:3306/car_rental_agency`, user `root`, empty password. To use other values without rebuilding, set `AUTOLOC_DB_URL`, `AUTOLOC_DB_USER` and `AUTOLOC_DB_PASSWORD` in Tomcat's environment. Uploaded vehicle photos are stored in `$CATALINA_BASE/autoloc-uploads`, or in the folder named by `AUTOLOC_UPLOAD_DIR`.

Dates use the Tomcat JVM time zone. For the Moroccan demo, add `-Duser.timezone=Africa/Casablanca` to the Tomcat JVM options. Tested with JDK 17, Tomcat 9.0.121 and MariaDB 10.4 (XAMPP).

To update a database that still has the old demo fleet, run [`db/migration_luxury_fleet.sql`](db/migration_luxury_fleet.sql) once; it keeps existing reservations and rentals.

## Demo accounts

All demo accounts use the password `Password123!`.

| Role | Email |
| --- | --- |
| Administrator | `admin@autoloc.ma` |
| Agent | `agent1@autoloc.ma` |
| Second agent | `agent2@autoloc.ma` |
| Customer | `client1@exemple.ma` |

A quick demo: sign in as the customer and book a car from today to tomorrow; sign in as an agent and record the pick-up, then the return; the customer can then open the invoice in **Mes factures** and print it or save it as PDF.

More details on the design are in [the technical notes](docs/technical-report.md).
