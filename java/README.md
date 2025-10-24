# Java Phase 1 Setup (TICKET-1, TICKET-2)

## Overview
This directory contains the Java implementation of the db-sql-orm application, migrated from Perl. The Java version intentionally maintains the same manual, error-prone raw query patterns as the Perl version to demonstrate pain points before ORM migration.

## Technology Choices

### Build Tool
- **Maven** - Standard, widely adopted Java build tool with straightforward configuration

### Java Version
- **Java 17** - Modern LTS version with good performance and feature support

### Dependencies

#### Web Framework
- **Spring Boot 3.3.4** (replaces Mojolicious::Lite from app.pl)
- No Spring Data or ORM to maintain raw query patterns
- Provides REST endpoint capabilities via `@RestController`

#### HTTP Client
- **OkHttp 4.12.0** (replaces LWP::UserAgent from SupabaseClient.pm)
- Modern HTTP client for manual request construction to Supabase REST API
- Maintains raw pattern: manual HTTP request building, no abstractions

#### JSON Serialization
- **Jackson 2.17.2** (replaces JSON module from SupabaseClient.pm)
- Standard JSON library, integrates well with Spring Boot

#### Database
- **PostgreSQL JDBC 42.7.4** (replaces DBI + DBD::Pg from DBConfig.pm)
- Direct JDBC access, no ORM layer
- Maintains raw SQL query construction patterns

#### Testing
- **JUnit 5** (via Spring Boot Starter Test)
- Standard Java testing framework

#### Environment Configuration
- **dotenv-java 3.0.0**
- Loads `../.env` file from repository root
- Mirrors Perl's manual environment file parsing behavior
- Supports same environment variables:
  - `SUPABASE_URL`
  - `SUPABASE_KEY`
  - `DB_HOST`
  - `DB_PORT`
  - `DB_NAME`
  - `DB_USER`
  - `DB_PASSWORD`

## Project Structure

```
java/
├── pom.xml                    # Maven configuration
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/dbsqlorm/
│   │   │       ├── Application.java       # Spring Boot entry point
│   │   │       ├── Env.java              # Environment variable loader
│   │   │       ├── client/               # Raw HTTP client (future: SupabaseClient port)
│   │   │       ├── controller/           # REST endpoints (future: app.pl routes)
│   │   │       └── model/                # Data models
│   │   └── resources/
│   │       └── application.properties    # Minimal Spring config
│   └── test/
│       └── java/
│           └── com/example/dbsqlorm/
│               └── ApplicationTests.java  # Basic Spring context test
└── README.md                 # This file
```

## Building and Running

### Prerequisites
- Java 17 or higher
- Maven 3.6+ (or use the Maven wrapper: `./mvnw`)

### Build Commands

```bash
# Add Maven wrapper (recommended, first time only)
cd java
mvn -N io.takari:maven:wrapper

# Build and run tests
./mvnw clean verify

# Or without wrapper
mvn clean verify

# Compile only
./mvnw compile

# Run the application
./mvnw spring-boot:run
```

### Environment Setup
The application will automatically load environment variables from `../.env` (repository root). Make sure the `.env` file exists with all required variables.

## Design Philosophy

This Java implementation **intentionally maintains raw, error-prone patterns** to match the Perl version:

- ✅ Manual HTTP request construction (no high-level API clients)
- ✅ String-based filter building (prone to errors)
- ✅ Manual JSON serialization/deserialization
- ✅ Raw SQL query strings (no query builders)
- ✅ Direct environment variable access (minimal abstraction)
- ❌ No ORM (Spring Data, Hibernate, etc.)
- ❌ No query builders or DSLs
- ❌ No type-safe API abstractions

This baseline demonstrates the pain points that will be addressed in later phases with proper ORM integration.

## Next Steps

Phase 2 will involve:
1. Port `SupabaseClient.pm` methods (select, insert, update, delete) to Java using OkHttp
2. Port REST API endpoints from `app.pl` to Spring Boot `@RestController`
3. Port test scenarios from `test_supabase_api.pl` to JUnit tests
4. Maintain manual relationship string building (e.g., `"categories(id,name),suppliers(id,name)"`)
5. Keep manual filter construction (e.g., `"id=eq.$id"`)

## Related Jira Tickets

- **GTM-55** - TICKET-1: Initialize Java Project Structure
- **GTM-56** - TICKET-2: Configure Dependencies and Environment

## Links

- Devin Session: https://app.devin.ai/sessions/0c72c9ff6f1049f88a557fce43543df4
- Repository: rohan-ramani-cog/db-sql-orm
