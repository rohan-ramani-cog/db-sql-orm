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
print "✓ Connected to database\n\n";

print "DEMO 1: Creating records with relationships\n";
print "-" x 60 . "\n";

my ($category, $supplier, $product);

try {
    $category = $schema->resultset('Category')->create({
        name => 'ORM Demo Category',
        description => 'Created via DBIx::Class ORM',
    });
    print "✓ Created category: " . $category->name . "\n";
    
    $supplier = $schema->resultset('Supplier')->create({
        name => 'ORM Demo Supplier',
        contact_name => 'Jane Doe',
        email => 'jane@example.com',
    });
    print "✓ Created supplier: " . $supplier->name . "\n";
    
    $product = $schema->resultset('Product')->create({
        name => 'ORM Demo Product',
        sku => 'ORM-DEMO-001',
        price => 99.99,
        cost => 50.00,
        description => 'Product created via ORM',
        category_id => $category->id,
        supplier_id => $supplier->id,
    });
    print "✓ Created product: " . $product->name . " (SKU: " . $product->sku . ")\n\n";
} catch {
    print "✗ Error: $_\n\n";
};

print "DEMO 2: Querying with automatic relationship loading\n";
print "-" x 60 . "\n";

if ($product) {
    try {
        my $p = $schema->resultset('Product')->find(
            { sku => 'ORM-DEMO-001' },
            { prefetch => ['category', 'supplier'] }
        );
        
        print "Product Details:\n";
        print "  Name: " . $p->name . "\n";
        print "  SKU: " . $p->sku . "\n";
        print "  Price: \$" . $p->price . "\n";
        print "  Category: " . $p->category->name . "\n";
        print "  Supplier: " . $p->supplier->name . " (" . $p->supplier->contact_name . ")\n\n";
    } catch {
        print "✗ Error: $_\n\n";
    };
}

print "DEMO 3: Updating records via ORM\n";
print "-" x 60 . "\n";

if ($product) {
    try {
        print "Old price: \$" . $product->price . "\n";
        $product->update({ price => 89.99 });
        print "New price: \$" . $product->price . "\n\n";
    } catch {
        print "✗ Error: $_\n\n";
    };
}

print "DEMO 4: Searching with conditions\n";
print "-" x 60 . "\n";

try {
    my @products = $schema->resultset('Product')->search(
        { price => { '>' => 50 } },
        { 
            prefetch => 'category',
            order_by => { -desc => 'price' },
        }
    );
    
    print "Products with price > \$50:\n";
    foreach my $p (@products) {
        printf "  - %s (\$%.2f) [%s]\n", $p->name, $p->price, $p->category->name;
    }
    print "\n";
} catch {
    print "✗ Error: $_\n\n";
};

print "DEMO 5: Cleaning up demo data\n";
print "-" x 60 . "\n";

try {
    $product->delete if $product;
    print "✓ Deleted product\n";
    
    $category->delete if $category;
    print "✓ Deleted category\n";
    
    $supplier->delete if $supplier;
    print "✓ Deleted supplier\n";
} catch {
    print "✗ Error during cleanup: $_\n";
};

print "\n" . "=" x 60 . "\n";
print "DBIx::Class ORM demonstration complete!\n";
print "=" x 60 . "\n";
