# Java Spring Boot Migration

Java Spring Boot implementation migrating from the Perl Mojolicious application.

## Prerequisites

- Java 17 or higher (OpenJDK recommended)
- No Maven installation required (uses Maven wrapper)

## Build

```bash
cd java
./mvnw clean install
```

## Run

```bash
./mvnw spring-boot:run
```

The application will start on http://localhost:8080

## Project Structure

- `src/main/java/com/cognition/dbsqlorm/`
  - `entity/` - JPA entities (TICKET-3)
  - `repository/` - JPA repositories (TICKET-4)
  - `service/` - Business logic services (TICKET-5)
  - `controller/` - REST API controllers (TICKET-7)
- `src/main/resources/`
  - `application.yml` - Configuration
  - `static/` - Static web resources (TICKET-9)

## Migration Status

- ✅ TICKET-1: Java Spring Boot project setup
- ⏳ TICKET-2: Configuration migration from .env
- ⏳ TICKET-3: JPA entities
- ⏳ TICKET-4: JPA repositories
- ⏳ TICKET-5: Service layer
- ⏳ TICKET-6: DTOs with validation
- ⏳ TICKET-7: REST controllers
- ⏳ TICKET-8: Exception handling
- ⏳ TICKET-9: Web UI migration
- ⏳ TICKET-10: Unit tests
- ⏳ TICKET-11: Integration tests

## Original Perl Application

The original Perl implementation is in the parent directory. See `../README.md` for details.

## Dependencies

This project includes:
- **Spring Boot Web** - REST API framework
- **Spring Data JPA** - ORM and data access
- **PostgreSQL JDBC** - Database driver
- **Lombok** - Reduce boilerplate code
- **Spring Boot DevTools** - Development productivity

## Configuration

Database configuration will be migrated from the `.env` file in TICKET-2. For now, the application uses placeholder database connection settings in `application.yml`.
