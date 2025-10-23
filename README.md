# PERL ORM Migration Demo - DBIx::Class

A PERL microservice that demonstrates migration from raw query patterns to ORM-based data access using DBIx::Class. This project showcases the transformation from manual SQL and REST API calls to clean, maintainable ORM operations.

## ✅ Phase 2 Complete: ORM Migration (WORKING)

Successfully migrated from raw queries to DBIx::Class ORM:
- **DBIx::Class Schema** - Auto-generated schema classes with relationship definitions
- **ORM-based API** - Clean data access layer with automatic relationship handling
- **Type Safety** - Proper data validation and type handling

**Database Tables:**
- **categories** - Product categories with hierarchical structure
- **suppliers** - Supplier information  
- **products** - Product catalog linked to categories and suppliers

**Demonstrated Operations:**
- ✅ INSERT - Creating records using ORM create() method
- ✅ SELECT - Reading data with automatic relationship prefetching
- ✅ UPDATE - Modifying records with ORM update() method
- ✅ DELETE - Removing records with ORM delete() method
- ✅ Relationships - Automatic JOIN handling via belongs_to/has_many
- ✅ Prefetch - Efficient data loading to avoid N+1 queries
- ✅ Web Interface - Visual data management with ORM backend

## Architecture

This application uses DBIx::Class ORM to demonstrate modern data access patterns:

- **ORM Pattern**: DBIx::Class with automatic relationship loading and type safety
- **Schema Layer**: Auto-generated schema classes from database structure
- **Data Access**: Clean, maintainable code with automatic SQL generation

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
├── cpanfile                 # Perl dependencies (includes DBIx::Class)
├── .env                     # Database credentials
├── lib/
│   ├── MyApp/
│   │   ├── DB.pm           # DBIx::Class connection module ⭐ NEW
│   │   └── Schema/         # ORM schema classes ⭐ NEW
│   │       ├── Schema.pm   # Main schema class
│   │       └── Result/     # Table result classes
│   │           ├── Category.pm
│   │           ├── Supplier.pm
│   │           └── Product.pm
│   ├── SupabaseClient.pm   # Legacy REST API client (kept for reference)
│   └── DBConfig.pm         # Legacy direct SQL (kept for reference)
├── app.pl                  # Web UI + REST API (migrated to ORM) ⭐ UPDATED
├── test_orm.pl             # ORM feature demonstration ⭐ NEW
├── test_db.pl              # Migrated to use ORM ⭐ UPDATED
├── test_supabase_api.pl    # Legacy REST demo (kept as "before" example)
└── start_web.sh            # Start web server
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

## ORM Benefits Achieved

The migration from raw queries to DBIx::Class ORM provides:

1. **Type Safety** - Proper data validation and type handling
2. **Automatic Relationships** - belongs_to/has_many relationships eliminate manual JOINs
3. **Clean Code** - Declarative queries instead of SQL strings
4. **Prefetch Optimization** - Efficient data loading to avoid N+1 queries
5. **Maintainability** - Schema changes propagate automatically
6. **Error Handling** - Better error messages and debugging

## ✅ Current Status

Phase 2 is **COMPLETE** and **WORKING**. The application successfully demonstrates:

- DBIx::Class ORM integration
- All CRUD operations using ORM
- Automatic relationship handling
- Clean, maintainable code
- Type-safe data access

## Testing the Application

Run the ORM demonstration script:
```bash
./test_orm.pl
```

Run the migrated test script:
```bash
./test_db.pl
```

Start the web application:
```bash
./start_web.sh
```
Then open your browser to http://localhost:3000

## Migration Details

This project demonstrates a complete migration from raw queries to ORM:

**Before (Raw Queries):**
- Manual SQL with string concatenation
- REST API calls with hand-crafted query strings
- Manual JOIN syntax and relationship handling
- Error-prone filter construction

**After (DBIx::Class ORM):**
- Declarative schema with relationship definitions
- Automatic SQL generation
- Type-safe queries with compile-time checking
- Clean, maintainable code with automatic relationship loading
