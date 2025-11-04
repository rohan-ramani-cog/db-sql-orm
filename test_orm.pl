#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use MyApp::DB;
use Try::Tiny;

print "=" x 60 . "\n";
print "DBIx::Class ORM Feature Demonstration\n";
print "=" x 60 . "\n\n";

my $schema = MyApp::DB->connect();
print "✓ Connected to database via DBIx::Class\n\n";

print "=" x 60 . "\n";
print "TEST 1: Create with relationships\n";
print "=" x 60 . "\n";

my ($category, $supplier, $product);

try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories',
    });
    print "✓ Created category: " . $category->name . "\n";
    
    $supplier = $schema->resultset('Supplier')->create({
        name => 'TechCorp',
        contact_name => 'John Doe',
        email => 'john@techcorp.com',
        phone => '555-1234',
        city => 'San Francisco',
        state => 'CA',
    });
    print "✓ Created supplier: " . $supplier->name . "\n";
    
    $product = $schema->resultset('Product')->create({
        name => 'Laptop',
        sku => 'LAP-001',
        price => 999.99,
        cost => 600.00,
        description => 'High-performance laptop',
        category_id => $category->id,
        supplier_id => $supplier->id,
    });
    print "✓ Created product: " . $product->name . " (SKU: " . $product->sku . ")\n\n";
} catch {
    print "✗ Failed to create records: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 2: Query with automatic JOIN (prefetch)\n";
print "=" x 60 . "\n";

try {
    my $product_with_relations = $schema->resultset('Product')->find(
        { sku => 'LAP-001' },
        { prefetch => ['category', 'supplier'] }
    );
    
    if ($product_with_relations) {
        print "✓ Product retrieved with relationships:\n";
        print "  Product: " . $product_with_relations->name . "\n";
        print "  Category: " . $product_with_relations->category->name . "\n";
        print "  Supplier: " . $product_with_relations->supplier->name . "\n";
        print "  Contact: " . $product_with_relations->supplier->contact_name . "\n\n";
    }
} catch {
    print "✗ Failed to query with relationships: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 3: Update using ORM\n";
print "=" x 60 . "\n";

try {
    my $old_price = $product->price;
    $product->update({ price => 899.99 });
    print "✓ Updated product price:\n";
    printf "  Old Price: \$%.2f\n", $old_price;
    printf "  New Price: \$%.2f\n\n", $product->price;
} catch {
    print "✗ Failed to update product: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 4: Complex search with conditions\n";
print "=" x 60 . "\n";

try {
    my @expensive_products = $schema->resultset('Product')->search(
        { price => { '>' => 500 } },
        {
            prefetch => 'category',
            order_by => { -desc => 'price' },
        }
    );
    
    print "✓ Found " . scalar(@expensive_products) . " products over \$500:\n";
    foreach my $p (@expensive_products) {
        printf "  - %s: \$%.2f [%s]\n", $p->name, $p->price, $p->category->name;
    }
    print "\n";
} catch {
    print "✗ Failed to search products: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 5: Counting records\n";
print "=" x 60 . "\n";

try {
    my $product_count = $schema->resultset('Product')->count;
    my $category_count = $schema->resultset('Category')->count;
    my $supplier_count = $schema->resultset('Supplier')->count;
    
    print "✓ Record counts:\n";
    print "  Products: $product_count\n";
    print "  Categories: $category_count\n";
    print "  Suppliers: $supplier_count\n\n";
} catch {
    print "✗ Failed to count records: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 6: Cleanup - Delete test data\n";
print "=" x 60 . "\n";

try {
    $product->delete if $product;
    print "✓ Deleted product\n";
    
    $category->delete if $category;
    print "✓ Deleted category\n";
    
    $supplier->delete if $supplier;
    print "✓ Deleted supplier\n\n";
} catch {
    print "✗ Failed to delete records: $_\n\n";
};

print "=" x 60 . "\n";
print "All ORM feature tests completed!\n";
print "=" x 60 . "\n";
