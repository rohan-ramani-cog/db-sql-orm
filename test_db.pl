#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use MyApp::DB;
use Data::Dumper;
use Try::Tiny;

print "=" x 60 . "\n";
print "PERL DBIx::Class ORM Demo - Products, Categories, Suppliers\n";
print "=" x 60 . "\n\n";

my $schema = MyApp::DB->connect();
print "✓ Connected to database via DBIx::Class\n\n";

# Test 1: Create a category using DBIx::Class ORM
print "=" x 60 . "\n";
print "TEST 1: Creating a category (DBIx::Class ->create())\n";
print "=" x 60 . "\n";

my $category_id;
my $category;
try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories',
    });
    $category_id = $category->id;
    
    print "✓ Category created with ID: $category_id\n";
    print "  Name: Electronics\n";
    print "  Description: Electronic devices and accessories\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

# Test 2: Create a supplier using DBIx::Class ORM
print "=" x 60 . "\n";
print "TEST 2: Creating a supplier (DBIx::Class ->create())\n";
print "=" x 60 . "\n";

my $supplier_id;
my $supplier;
try {
    $supplier = $schema->resultset('Supplier')->create({
        name => 'TechCorp Supplies',
        contact_name => 'John Smith',
        email => 'john@techcorp.com',
        phone => '555-0123',
        city => 'San Francisco',
        state => 'CA',
    });
    $supplier_id = $supplier->id;
    
    print "✓ Supplier created with ID: $supplier_id\n";
    print "  Name: TechCorp Supplies\n";
    print "  Contact: John Smith\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

# Test 3: Create a product using DBIx::Class ORM with foreign keys
print "=" x 60 . "\n";
print "TEST 3: Creating a product (DBIx::Class ->create() with FKs)\n";
print "=" x 60 . "\n";

my $product_id;
my $product;
if ($category_id && $supplier_id) {
    try {
        $product = $schema->resultset('Product')->create({
            name => 'Wireless Mouse',
            description => 'Ergonomic wireless mouse with USB receiver',
            sku => 'MOUSE-001',
            price => 29.99,
            cost => 15.50,
            category_id => $category_id,
            supplier_id => $supplier_id,
        });
        $product_id = $product->id;
        
        print "✓ Product created with ID: $product_id\n";
        print "  Name: Wireless Mouse\n";
        print "  SKU: MOUSE-001\n";
        print "  Price: \$29.99\n\n";
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

# Test 4: Read product with automatic JOINs via DBIx::Class relationships
print "=" x 60 . "\n";
print "TEST 4: Reading product with JOINs (DBIx::Class ->prefetch)\n";
print "=" x 60 . "\n";

if ($product_id) {
    try {
        my $product = $schema->resultset('Product')->find(
            { id => $product_id },
            { prefetch => ['category', 'supplier'] }
        );
        
        if ($product) {
            print "✓ Product retrieved:\n";
            print "  Product: " . $product->name . " (" . $product->sku . ")\n";
            print "  Description: " . $product->description . "\n";
            printf "  Price: \$%.2f\n", $product->price;
            printf "  Cost: \$%.2f\n", $product->cost;
            print "  Category: " . $product->category->name . "\n";
            print "  Supplier: " . $product->supplier->name . "\n\n";
        }
    } catch {
        print "✗ Failed to read product: $_\n\n";
    };
}

# Test 5: Update product price using DBIx::Class ORM
print "=" x 60 . "\n";
print "TEST 5: Updating product price (DBIx::Class ->update())\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        my $new_price = 24.99;
        $product->update({ price => $new_price });
        
        print "✓ Product price updated:\n";
        print "  Old Price: \$29.99\n";
        printf "  New Price: \$%.2f\n\n", $product->price;
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

# Test 6: List all products using DBIx::Class ORM
print "=" x 60 . "\n";
print "TEST 6: Listing all products (DBIx::Class ->search())\n";
print "=" x 60 . "\n";

try {
    my @products = $schema->resultset('Product')->search(
        {},
        {
            prefetch => 'category',
            order_by => 'name',
        }
    );
    
    my $count = 0;
    foreach my $p (@products) {
        $count++;
        printf "  %d. %s (%s) - \$%.2f [%s]\n",
            $count, $p->name, $p->sku, $p->price, $p->category->name;
    }
    
    print "\n✓ Found $count product(s)\n\n";
} catch {
    print "✗ Failed to list products: $_\n\n";
};

# Test 7: Clean up - Delete the test data using DBIx::Class ORM
print "=" x 60 . "\n";
print "TEST 7: Cleaning up test data (DBIx::Class ->delete())\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        $product->delete;
        print "✓ Deleted product\n";
    } catch {
        print "✗ Failed to delete product: $_\n";
    };
}

if ($category) {
    try {
        $category->delete;
        print "✓ Deleted category\n";
    } catch {
        print "✗ Failed to delete category: $_\n";
    };
}

if ($supplier) {
    try {
        $supplier->delete;
        print "✓ Deleted supplier\n";
    } catch {
        print "✗ Failed to delete supplier: $_\n";
    };
}

print "\n" . "=" x 60 . "\n";
print "All tests completed!\n";
print "=" x 60 . "\n";
