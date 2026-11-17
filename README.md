# AutoLoc

AutoLoc is a French-language car rental application for Java 17, Struts 2, Hibernate, MySQL 8 and Tomcat 9.

## Run locally

1. Import `db/car_rental_schema.sql` into an empty MySQL instance. It creates `car_rental_agency`.
2. For a demonstration database, import `db/seed.sql` after the schema. It adds the demo catalogue, accounts, maintenance records, and rental history in a single transaction. An empty catalogue can be seeded alongside existing accounts. If you already imported `db/seed_base_data.sql`, the consolidated seed can add the history to that demo catalogue before you make bookings. Re-importing after the demo history is installed leaves the rows unchanged.
3. Run `mvn package`. Deploy `target/CarRental.war` to Tomcat 9 and open `http://localhost:8080/CarRental/`.
4. If necessary, set `AUTOLOC_DB_URL`, `AUTOLOC_DB_USER`, and `AUTOLOC_DB_PASSWORD` in the Tomcat process environment. Defaults are `jdbc:mysql://localhost:3306/car_rental_agency`, `root`, and an empty password for local setup. Hibernate validates the imported schema.
5. Uploaded vehicle photos are kept in `$CATALINA_BASE/autoloc-uploads`. Set `AUTOLOC_UPLOAD_DIR` to use a different writable directory.

The application bundles illustrative photos for the seeded vehicle models. An agent can replace the illustration by uploading a vehicle photo from **Flotte → Modifier**.

Booking dates and pickup/return times use the Tomcat JVM time zone. For the Moroccan demo, use `-Duser.timezone=Africa/Casablanca` in the Tomcat JVM options if the server uses a different time zone.

| Demo role | Email |
| --- | --- |
| Administrator | `admin@autoloc.ma` |
| Agent | `agent1@autoloc.ma` |
| Customer | `client1@exemple.ma` |

The demo accounts use `Password123!`. For a local demonstration, sign in as a customer, book an available vehicle for today with a return date tomorrow, then sign in as an agent and process pickup and return. The customer can open the generated invoice in **Mes factures** and print or save it to PDF.

## Machine learning handoff

The schema retains `ml_training_runs` and `ml_forecasts`. The `admin-ml` action provides the entry point for your integration and displays the empty state. Add your implementation behind a business interface in `ma.uir.awd.metier`, with training data read via a DAO. The seeded rentals include pickup time and the category snapshot needed to group weekly rental demand.

See [the technical report](docs/technical-report.md) for the application architecture, lifecycle rules and seed design.
