# PERL Raw Query Pattern to ORM Migration Demo

A PERL microservice POC that demonstrates raw query patterns using Supabase REST API. This project serves as the "before" state for demonstrating Devin's ability to migrate from raw queries to ORM-based data access.

## ✅ Phase 1 Complete: Raw Query Patterns + Web UI (WORKING)

Successfully implemented a working PERL application with:
- **Interactive Web UI** - Browser-based interface for managing data
- **RESTful API** - Backend with raw query patterns
- **Raw Query Client** - Direct Supabase API calls

**Database Tables:**
- **categories** - Product categories with hierarchical structure
- **suppliers** - Supplier information  
- **products** - Product catalog linked to categories and suppliers

**Demonstrated Operations:**
- ✅ INSERT - Creating records with raw data manipulation
- ✅ SELECT - Reading data with manual relationship handling
- ✅ UPDATE - Modifying records with raw queries
- ✅ DELETE - Removing records
- ✅ JOINs - Manual relationship traversal (categories, suppliers)
- ✅ Aggregations - COUNT queries across tables
- ✅ Web Interface - Visual data management

## Architecture

This POC uses Supabase REST API to demonstrate raw query patterns that are candidates for ORM migration:

- **Raw Pattern**: Manual HTTP requests with hand-crafted query strings
- **Target Pattern**: ORM with automatic relationship loading and type safety

## Prerequisites

- Perl 5.x (version 5.10 or higher)
- cpanm (CPAN Minus) for dependency management  
- Supabase project configured (✅ Complete)
- Mozilla::CA for SSL certificate verification

## Setup

### 1. Install Perl Dependencies

```bash
cpanm --installdeps .
```

Or if you don't have cpanm:

```bash
curl -L https://cpanmin.us | perl - --sudo App::cpanminus
cpanm --installdeps .
```

### 2. Configure Supabase Connection

The `.env` file is already configured with your Supabase credentials:
- `SUPABASE_URL`: Your project URL
- `SUPABASE_KEY`: Anon/public API key

### 3. Run the Demo

**Option A: Web UI (Recommended)**
```bash
./start_web.sh
```
Then open your browser to http://localhost:3000

**Option B: Command Line Demo**
```bash
./start.sh
```
This executes `test_supabase_api.pl` which demonstrates all raw query patterns in the terminal.

## Project Structure

```
.
├── README.md                # Project documentation
├── README_SETUP.md          # Setup notes and approach decisions
├── DEMO_COMPLETE.md         # Phase 1 completion summary
├── cpanfile                 # Perl dependencies
├── .env                     # Supabase credentials (configured)
├── .env.example             # Environment template
├── .gitignore               # Git patterns
├── lib/
│   ├── SupabaseClient.pm    # Raw query client (before ORM)
│   └── DBConfig.pm          # Postgres config (alternative)
├── app.pl                   # Web UI + REST API ⭐ NEW
├── start_web.sh             # Start web server ⭐ NEW
├── start.sh                 # Run CLI demo
├── test_supabase_api.pl     # Raw query demo (CLI)
└── test_db.pl               # Direct Postgres version (backup)
```

## Database Tables Used

### categories
- `id` (UUID, primary key)
- `name` (text, unique)
- `description` (text, nullable)
- `parent_category_id` (UUID, nullable, self-reference)
- `created_at`, `updated_at` (timestamps)

### suppliers
- `id` (UUID, primary key)
- `name` (text)
- `contact_name`, `email`, `phone` (text, nullable)
- `address`, `city`, `state`, `zip_code` (text, nullable)
- `created_at`, `updated_at` (timestamps)

### products
- `id` (UUID, primary key)
- `name` (text)
- `description` (text, nullable)
- `sku` (text, unique)
- `price`, `cost` (numeric)
- `category_id` (UUID, foreign key to categories)
- `supplier_id` (UUID, foreign key to suppliers)
- `created_at`, `updated_at` (timestamps)

## Raw Query Patterns Demonstrated

The `test_supabase_api.pl` script demonstrates problematic patterns ready for ORM migration:

1. **Manual INSERT** - Hand-crafting insert payloads
2. **Manual SELECT with JOINs** - String-based relationship queries  
3. **Manual UPDATE** - Building filter strings manually
4. **Manual DELETE** - Raw filter construction
5. **Manual Aggregations** - Counting across tables with raw queries

**Pain Points (Candidates for ORM Migration):**
- No type safety
- Manual relationship handling
- String-based query construction
- Error-prone filter building
- No automatic validation
- Repetitive CRUD boilerplate

## ✅ Current Status

Phase 1 is **COMPLETE** and **WORKING**. The application successfully demonstrates:

- Raw query patterns accessing Supabase
- All CRUD operations functioning
- Relationship traversal (manual JOINs)
- Data aggregation (COUNT queries)
- Ready for ORM migration by Devin

## 🚀 Phase 2: Java Spring Boot Migration (In Progress)

Java Spring Boot implementation is being developed in the `java/` directory:
- **Build Tool**: Maven (with wrapper - no installation needed)
- **Java Version**: 17
- **Framework**: Spring Boot 3.x with Spring Data JPA
- **Target**: Replace raw query patterns with ORM-based data access

See `java/README.md` for build and run instructions.

**Migration Progress:**
- ✅ TICKET-1: Project setup complete
- ⏳ TICKET-2: Configuration migration (next)
- ⏳ TICKET-3-11: Data layer, business logic, REST API, web UI, and testing

## For Devin Demo

This POC provides:
- **Clear "before" state**: Raw query patterns with pain points
- **Real database**: Working Supabase connection
- **Realistic scope**: 3 tables with relationships
- **Migration path**: Easy to identify ORM opportunities
- **Testable**: Working demo to verify migration success
