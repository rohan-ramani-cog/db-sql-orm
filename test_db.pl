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
print "✓ Connected to database using DBIx::Class ORM\n\n";

print "=" x 60 . "\n";
print "TEST 1: Creating a category (DBIx::Class ORM)\n";
print "=" x 60 . "\n";

my $category;
try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories',
    });
    
    print "✓ Category created with ID: " . $category->id . "\n";
    print "  Name: " . $category->name . "\n";
    print "  Description: " . $category->description . "\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 2: Creating a supplier (DBIx::Class ORM)\n";
print "=" x 60 . "\n";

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
    
    print "✓ Supplier created with ID: " . $supplier->id . "\n";
    print "  Name: " . $supplier->name . "\n";
    print "  Contact: " . $supplier->contact_name . "\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

print "=" x 60 . "\n";
print "TEST 3: Creating a product (DBIx::Class ORM with FKs)\n";
print "=" x 60 . "\n";

my $product;
if ($category && $supplier) {
    try {
        $product = $schema->resultset('Product')->create({
            name => 'Wireless Mouse',
            description => 'Ergonomic wireless mouse with USB receiver',
            sku => 'MOUSE-001',
            price => 29.99,
            cost => 15.50,
            category_id => $category->id,
            supplier_id => $supplier->id,
        });
        
        print "✓ Product created with ID: " . $product->id . "\n";
        print "  Name: " . $product->name . "\n";
        print "  SKU: " . $product->sku . "\n";
        print "  Price: \$" . $product->price . "\n\n";
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

print "=" x 60 . "\n";
print "TEST 4: Reading product with relationships (DBIx::Class prefetch)\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        my $product_with_relations = $schema->resultset('Product')->find(
            { id => $product->id },
            { prefetch => ['category', 'supplier'] }
        );
        
        if ($product_with_relations) {
            print "✓ Product retrieved:\n";
            print "  Product: " . $product_with_relations->name . " (" . $product_with_relations->sku . ")\n";
            print "  Description: " . $product_with_relations->description . "\n";
            printf "  Price: \$%.2f\n", $product_with_relations->price;
            printf "  Cost: \$%.2f\n", $product_with_relations->cost;
            print "  Category: " . $product_with_relations->category->name . "\n";
            print "  Supplier: " . $product_with_relations->supplier->name . "\n\n";
        }
    } catch {
        print "✗ Failed to read product: $_\n\n";
    };
}

print "=" x 60 . "\n";
print "TEST 5: Updating product price (DBIx::Class ORM)\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        my $old_price = $product->price;
        my $new_price = 24.99;
        $product->update({ price => $new_price });
        
        print "✓ Product price updated:\n";
        printf "  Old Price: \$%.2f\n", $old_price;
        printf "  New Price: \$%.2f\n\n", $product->price;
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

print "=" x 60 . "\n";
print "TEST 6: Listing all products (DBIx::Class with prefetch)\n";
print "=" x 60 . "\n";

try {
    my @products = $schema->resultset('Product')->search(
        {},
        {
            prefetch => ['category'],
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

print "=" x 60 . "\n";
print "TEST 7: Cleaning up test data (DBIx::Class ORM)\n";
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
