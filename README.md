# PERL ORM-Based Data Access Demo

A PERL microservice POC demonstrating modern ORM-based data access using DBIx::Class. This project successfully migrated from raw query patterns to a robust, type-safe ORM architecture.

## ✅ ORM Migration Complete: DBIx::Class + Web UI (WORKING)

Successfully implemented a working PERL application with:
- **Interactive Web UI** - Browser-based interface for managing data
- **RESTful API** - Backend using DBIx::Class ORM
- **ORM Data Access** - Type-safe, relationship-aware queries

**Database Tables:**
- **categories** - Product categories with hierarchical structure
- **suppliers** - Supplier information  
- **products** - Product catalog linked to categories and suppliers

**Demonstrated Operations:**
- ✅ INSERT - Creating records with ORM ->create()
- ✅ SELECT - Reading data with automatic relationship loading
- ✅ UPDATE - Modifying records with ORM ->update()
- ✅ DELETE - Removing records with ORM ->delete()
- ✅ JOINs - Automatic relationship traversal via prefetch
- ✅ Aggregations - COUNT queries using ORM ->count()
- ✅ Web Interface - Visual data management

## Architecture

This POC uses DBIx::Class ORM for type-safe, relationship-aware data access:

- **ORM Layer**: DBIx::Class with auto-generated schema classes
- **Connection Module**: MyApp::DB for database connection management
- **Schema Classes**: Auto-mapped from PostgreSQL database structure
- **Relationships**: Automatic JOIN handling via belongs_to/has_many
- **Type Safety**: Column-level type definitions and validation

## Prerequisites

- Perl 5.x (version 5.10 or higher)
- cpanm (CPAN Minus) for dependency management  
- PostgreSQL database (Supabase or local)
- DBIx::Class and related ORM dependencies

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

### 2. Configure Database Connection

The `.env` file is already configured with your PostgreSQL credentials:
- `DB_HOST`: PostgreSQL host
- `DB_PORT`: PostgreSQL port (default: 5432)
- `DB_NAME`: Database name
- `DB_USER`: Database user
- `DB_PASSWORD`: Database password

### 3. Run the Demo

**Option A: Web UI (Recommended)**
```bash
./start_web.sh
```
Then open your browser to http://localhost:3000

**Option B: Command Line Demo - DBIx::Class**
```bash
perl test_db.pl
```
This demonstrates DBIx::Class ORM operations in the terminal.

**Option C: ORM Feature Demo**
```bash
perl test_orm.pl
```
This showcases advanced DBIx::Class features including relationships, complex searches, and counting.

## Project Structure

```
.
├── README.md                # Project documentation
├── cpanfile                 # Perl dependencies (with DBIx::Class)
├── .env                     # Database credentials (configured)
├── .gitignore               # Git patterns
├── lib/
│   ├── MyApp/
│   │   ├── DB.pm            # Database connection module ⭐ ORM
│   │   └── Schema/          # DBIx::Class schema ⭐ ORM
│   │       ├── Schema.pm    # Main schema class
│   │       └── Result/      # Table result classes
│   │           ├── Category.pm    # Categories table
│   │           ├── Product.pm     # Products table
│   │           └── Supplier.pm    # Suppliers table
│   ├── SupabaseClient.pm    # Legacy REST API client
│   └── DBConfig.pm          # Legacy direct connection
├── app.pl                   # Web UI + REST API (DBIx::Class) ⭐ ORM
├── start_web.sh             # Start web server
├── test_db.pl               # DBIx::Class ORM demo (CLI) ⭐ ORM
└── test_orm.pl              # Advanced ORM features demo ⭐ NEW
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

## DBIx::Class ORM Features Demonstrated

The `test_db.pl` and `test_orm.pl` scripts demonstrate modern ORM patterns:

1. **ORM INSERT** - Type-safe record creation with ->create()
2. **ORM SELECT with JOINs** - Automatic relationship loading via prefetch
3. **ORM UPDATE** - Object-oriented updates with ->update()
4. **ORM DELETE** - Simple record deletion with ->delete()
5. **ORM Aggregations** - Counting and searching with ->count() and ->search()
6. **Complex Queries** - Advanced search conditions and ordering

**ORM Benefits:**
- ✅ Full type safety with column definitions
- ✅ Automatic relationship handling (belongs_to, has_many)
- ✅ Object-oriented query construction
- ✅ Built-in validation and error handling
- ✅ Reduced boilerplate code
- ✅ Database-agnostic queries

## ✅ Current Status

ORM Migration is **COMPLETE** and **WORKING**. The application successfully demonstrates:

- DBIx::Class ORM-based data access
- All CRUD operations via ORM
- Automatic relationship handling (prefetch, belongs_to, has_many)
- Type-safe queries and updates
- Clean separation between data layer and business logic

## Migration Summary

Successfully migrated from raw query patterns to DBIx::Class ORM:

1. **Dependencies Added**
   - DBIx::Class core module
   - DBIx::Class::Schema::Loader for schema generation
   - DBIx::Class::InflateColumn::DateTime for timestamp handling
   - DBIx::Class::TimeStamp for automatic timestamp updates

2. **Schema Classes Created**
   - `lib/MyApp/Schema.pm` - Main schema class
   - `lib/MyApp/Schema/Result/Category.pm` - Categories with self-reference
   - `lib/MyApp/Schema/Result/Supplier.pm` - Supplier information
   - `lib/MyApp/Schema/Result/Product.pm` - Products with FK relationships

3. **Code Migrated**
   - `app.pl` - All routes now use DBIx::Class instead of SupabaseClient
   - `test_db.pl` - Migrated from raw SQL to ORM operations
   - `test_orm.pl` - New demonstration of advanced ORM features

## Testing the Application

The application provides multiple ways to verify ORM functionality:

- **Web Interface**: `./start_web.sh` and visit http://localhost:3000
- **Basic ORM Demo**: `perl test_db.pl` - Shows 7 ORM operations
- **Advanced Features**: `perl test_orm.pl` - Demonstrates complex queries and relationships
