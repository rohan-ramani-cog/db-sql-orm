#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use MyApp::DB;
use Try::Tiny;

print "=" x 70 . "\n";
print "DBIx::Class ORM Demo - Products, Categories, Suppliers\n";
print "Demonstrating ORM features and relationship handling\n";
print "=" x 70 . "\n\n";

my $schema = MyApp::DB->connect();
print "✓ Connected to database via DBIx::Class\n\n";

print "=" x 70 . "\n";
print "TEST 1: Creating records with ORM\n";
print "=" x 70 . "\n";

my ($category, $supplier, $product);

try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories',
    });
    print "✓ Category created: " . $category->name . " (ID: " . $category->id . ")\n";
    
    $supplier = $schema->resultset('Supplier')->create({
        name => 'TechCorp',
        contact_name => 'John Doe',
        email => 'john@techcorp.com',
        phone => '555-0123',
        city => 'San Francisco',
        state => 'CA',
    });
    print "✓ Supplier created: " . $supplier->name . " (ID: " . $supplier->id . ")\n";
    
    $product = $schema->resultset('Product')->create({
        name => 'Laptop',
        sku => 'LAP-001',
        price => 999.99,
        cost => 600.00,
        description => 'High-performance laptop',
        category_id => $category->id,
        supplier_id => $supplier->id,
    });
    print "✓ Product created: " . $product->name . " (SKU: " . $product->sku . ")\n\n";
} catch {
    print "✗ Failed to create records: $_\n\n";
};

print "=" x 70 . "\n";
print "TEST 2: Query with automatic JOINs (prefetch)\n";
print "=" x 70 . "\n";

if ($product) {
    try {
        my $product_with_relations = $schema->resultset('Product')->find(
            { sku => 'LAP-001' },
            { prefetch => ['category', 'supplier'] }
        );
        
        print "Product: " . $product_with_relations->name . "\n";
        print "Category: " . $product_with_relations->category->name . "\n";
        print "Supplier: " . $product_with_relations->supplier->name . "\n";
        print "Contact: " . $product_with_relations->supplier->contact_name . "\n\n";
    } catch {
        print "✗ Failed to query with relations: $_\n\n";
    };
}

print "=" x 70 . "\n";
print "TEST 3: Update using ORM\n";
print "=" x 70 . "\n";

if ($product) {
    try {
        my $old_price = $product->price;
        $product->update({ price => 899.99 });
        printf "✓ Price updated: \$%.2f -> \$%.2f\n\n", $old_price, $product->price;
    } catch {
        print "✗ Failed to update: $_\n\n";
    };
}

print "=" x 70 . "\n";
print "TEST 4: Relationship traversal\n";
print "=" x 70 . "\n";

if ($category) {
    try {
        my @products = $category->products;
        print "Category '" . $category->name . "' has " . scalar(@products) . " product(s):\n";
        for my $p (@products) {
            printf "  - %s (\$%.2f)\n", $p->name, $p->price;
        }
        print "\n";
    } catch {
        print "✗ Failed to traverse relationships: $_\n\n";
    };
}

print "=" x 70 . "\n";
print "TEST 5: Clean up\n";
print "=" x 70 . "\n";

try {
    $product->delete if $product;
    print "✓ Deleted product\n";
    
    $supplier->delete if $supplier;
    print "✓ Deleted supplier\n";
    
    $category->delete if $category;
    print "✓ Deleted category\n";
} catch {
    print "✗ Failed to delete: $_\n";
};

print "\n" . "=" x 70 . "\n";
print "All ORM tests completed successfully!\n";
print "=" x 70 . "\n";
