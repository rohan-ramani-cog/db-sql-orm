#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use DBConfig;
use Data::Dumper;
use Try::Tiny;

print "=" x 60 . "\n";
print "PERL Raw SQL Demo - Products, Categories, Suppliers\n";
print "=" x 60 . "\n\n";

# Initialize database connection
my $config = DBConfig->new();
my $dbh = $config->get_connection();

# Test 1: Create a category using raw SQL INSERT
print "=" x 60 . "\n";
print "TEST 1: Creating a category (RAW SQL INSERT)\n";
print "=" x 60 . "\n";

my $category_id;
try {
    my $sql = q{
        INSERT INTO categories (name, description)
        VALUES (?, ?)
        RETURNING id
    };
    
    my $sth = $dbh->prepare($sql);
    $sth->execute('Electronics', 'Electronic devices and accessories');
    
    my $row = $sth->fetchrow_hashref;
    $category_id = $row->{id};
    
    print "✓ Category created with ID: $category_id\n";
    print "  Name: Electronics\n";
    print "  Description: Electronic devices and accessories\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

# Test 2: Create a supplier using raw SQL INSERT
print "=" x 60 . "\n";
print "TEST 2: Creating a supplier (RAW SQL INSERT)\n";
print "=" x 60 . "\n";

my $supplier_id;
try {
    my $sql = q{
        INSERT INTO suppliers (name, contact_name, email, phone, city, state)
        VALUES (?, ?, ?, ?, ?, ?)
        RETURNING id
    };
    
    my $sth = $dbh->prepare($sql);
    $sth->execute(
        'TechCorp Supplies',
        'John Smith',
        'john@techcorp.com',
        '555-0123',
        'San Francisco',
        'CA'
    );
    
    my $row = $sth->fetchrow_hashref;
    $supplier_id = $row->{id};
    
    print "✓ Supplier created with ID: $supplier_id\n";
    print "  Name: TechCorp Supplies\n";
    print "  Contact: John Smith\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

# Test 3: Create a product using raw SQL INSERT with foreign keys
print "=" x 60 . "\n";
print "TEST 3: Creating a product (RAW SQL INSERT with FKs)\n";
print "=" x 60 . "\n";

my $product_id;
if ($category_id && $supplier_id) {
    try {
        my $sql = q{
            INSERT INTO products (name, description, sku, price, cost, category_id, supplier_id)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            RETURNING id
        };
        
        my $sth = $dbh->prepare($sql);
        $sth->execute(
            'Wireless Mouse',
            'Ergonomic wireless mouse with USB receiver',
            'MOUSE-001',
            29.99,
            15.50,
            $category_id,
            $supplier_id
        );
        
        my $row = $sth->fetchrow_hashref;
        $product_id = $row->{id};
        
        print "✓ Product created with ID: $product_id\n";
        print "  Name: Wireless Mouse\n";
        print "  SKU: MOUSE-001\n";
        print "  Price: \$29.99\n\n";
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

# Test 4: Read product with JOIN to get category and supplier info
print "=" x 60 . "\n";
print "TEST 4: Reading product with JOINs (RAW SQL SELECT)\n";
print "=" x 60 . "\n";

if ($product_id) {
    try {
        my $sql = q{
            SELECT 
                p.id, p.name AS product_name, p.description, p.sku,
                p.price, p.cost,
                c.name AS category_name,
                s.name AS supplier_name,
                s.contact_name AS supplier_contact
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            LEFT JOIN suppliers s ON p.supplier_id = s.id
            WHERE p.id = ?
        };
        
        my $sth = $dbh->prepare($sql);
        $sth->execute($product_id);
        
        my $product = $sth->fetchrow_hashref;
        
        if ($product) {
            print "✓ Product retrieved:\n";
            print "  Product: $product->{product_name} ($product->{sku})\n";
            print "  Description: $product->{description}\n";
            printf "  Price: \$%.2f\n", $product->{price};
            printf "  Cost: \$%.2f\n", $product->{cost};
            print "  Category: $product->{category_name}\n";
            print "  Supplier: $product->{supplier_name}\n\n";
        }
    } catch {
        print "✗ Failed to read product: $_\n\n";
    };
}

# Test 5: Update product price using raw SQL UPDATE
print "=" x 60 . "\n";
print "TEST 5: Updating product price (RAW SQL UPDATE)\n";
print "=" x 60 . "\n";

if ($product_id) {
    try {
        my $new_price = 24.99;
        my $sql = q{
            UPDATE products
            SET price = ?, updated_at = NOW()
            WHERE id = ?
            RETURNING price
        };
        
        my $sth = $dbh->prepare($sql);
        $sth->execute($new_price, $product_id);
        
        my $row = $sth->fetchrow_hashref;
        
        print "✓ Product price updated:\n";
        print "  Old Price: \$29.99\n";
        printf "  New Price: \$%.2f\n\n", $row->{price};
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

# Test 6: List all products
print "=" x 60 . "\n";
print "TEST 6: Listing all products (RAW SQL SELECT)\n";
print "=" x 60 . "\n";

try {
    my $sql = q{
        SELECT 
            p.name, p.sku, p.price,
            c.name AS category
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.id
        ORDER BY p.name
    };
    
    my $sth = $dbh->prepare($sql);
    $sth->execute();
    
    my $count = 0;
    while (my $row = $sth->fetchrow_hashref) {
        $count++;
        printf "  %d. %s (%s) - \$%.2f [%s]\n",
            $count, $row->{name}, $row->{sku}, $row->{price}, $row->{category};
    }
    
    print "\n✓ Found $count product(s)\n\n";
} catch {
    print "✗ Failed to list products: $_\n\n";
};

# Test 7: Clean up - Delete the test data
print "=" x 60 . "\n";
print "TEST 7: Cleaning up test data (RAW SQL DELETE)\n";
print "=" x 60 . "\n";

if ($product_id) {
    try {
        my $sql = q{ DELETE FROM products WHERE id = ? };
        my $sth = $dbh->prepare($sql);
        $sth->execute($product_id);
        print "✓ Deleted product\n";
    } catch {
        print "✗ Failed to delete product: $_\n";
    };
}

if ($category_id) {
    try {
        my $sql = q{ DELETE FROM categories WHERE id = ? };
        my $sth = $dbh->prepare($sql);
        $sth->execute($category_id);
        print "✓ Deleted category\n";
    } catch {
        print "✗ Failed to delete category: $_\n";
    };
}

if ($supplier_id) {
    try {
        my $sql = q{ DELETE FROM suppliers WHERE id = ? };
        my $sth = $dbh->prepare($sql);
        $sth->execute($supplier_id);
        print "✓ Deleted supplier\n";
    } catch {
        print "✗ Failed to delete supplier: $_\n";
    };
}

print "\n" . "=" x 60 . "\n";
print "All tests completed!\n";
print "=" x 60 . "\n";

$config->disconnect($dbh);
