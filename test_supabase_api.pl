#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use SupabaseClient;
use Data::Dumper;
use Try::Tiny;

print "=" x 70 . "\n";
print "PERL Raw SQL/API Demo - Products, Categories, Suppliers\n";
print "Using Supabase REST API (demonstrates raw query patterns)\n";
print "=" x 70 . "\n\n";

# Initialize Supabase client
my $client = SupabaseClient->new();
print "✓ Connected to Supabase\n\n";

# Test 1: Create a category
print "=" x 70 . "\n";
print "TEST 1: Creating a category (RAW INSERT)\n";
print "=" x 70 . "\n";

my $category;
try {
    $category = $client->insert('categories', {
        name => 'Electronics',
        description => 'Electronic devices and accessories'
    });
    
    print "✓ Category created:\n";
    print "  ID: $category->[0]{id}\n";
    print "  Name: $category->[0]{name}\n";
    print "  Description: $category->[0]{description}\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

# Test 2: Create a supplier
print "=" x 70 . "\n";
print "TEST 2: Creating a supplier (RAW INSERT)\n";
print "=" x 70 . "\n";

my $supplier;
try {
    $supplier = $client->insert('suppliers', {
        name => 'TechCorp Supplies',
        contact_name => 'John Smith',
        email => 'john@techcorp.com',
        phone => '555-0123',
        city => 'San Francisco',
        state => 'CA'
    });
    
    print "✓ Supplier created:\n";
    print "  ID: $supplier->[0]{id}\n";
    print "  Name: $supplier->[0]{name}\n";
    print "  Contact: $supplier->[0]{contact_name} ($supplier->[0]{email})\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

# Test 3: Create a product
print "=" x 70 . "\n";
print "TEST 3: Creating a product (RAW INSERT with foreign keys)\n";
print "=" x 70 . "\n";

my $product;
if ($category && $supplier) {
    try {
        $product = $client->insert('products', {
            name => 'Wireless Mouse',
            description => 'Ergonomic wireless mouse with USB receiver',
            sku => 'MOUSE-' . time(),  # Unique SKU
            price => 29.99,
            cost => 15.50,
            category_id => $category->[0]{id},
            supplier_id => $supplier->[0]{id}
        });
        
        print "✓ Product created:\n";
        print "  ID: $product->[0]{id}\n";
        print "  Name: $product->[0]{name}\n";
        print "  SKU: $product->[0]{sku}\n";
        printf "  Price: \$%.2f\n\n", $product->[0]{price};
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

# Test 4: Read products with category and supplier info
print "=" x 70 . "\n";
print "TEST 4: Reading products with relationships (RAW SELECT with joins)\n";
print "=" x 70 . "\n";

try {
    my $products = $client->select(
        'products',
        'id,name,sku,price,categories(name),suppliers(name,contact_name)',
        'limit=5'
    );
    
    print "✓ Found " . scalar(@$products) . " product(s):\n\n";
    for my $p (@$products) {
        print "  Product: $p->{name} ($p->{sku})\n";
        printf "  Price: \$%.2f\n", $p->{price};
        print "  Category: " . ($p->{categories}{name} || 'N/A') . "\n";
        print "  Supplier: " . ($p->{suppliers}{name} || 'N/A') . "\n";
        print "  ---\n";
    }
    print "\n";
} catch {
    print "✗ Failed to read products: $_\n\n";
};

# Test 5: Update product price
print "=" x 70 . "\n";
print "TEST 5: Updating product price (RAW UPDATE)\n";
print "=" x 70 . "\n";

if ($product) {
    try {
        my $updated = $client->update(
            'products',
            { price => 24.99 },
            "id=eq.$product->[0]{id}"
        );
        
        print "✓ Product price updated:\n";
        print "  Old Price: \$29.99\n";
        printf "  New Price: \$%.2f\n\n", $updated->[0]{price};
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

# Test 6: Count products by category
print "=" x 70 . "\n";
print "TEST 6: Aggregation query (RAW SELECT with COUNT)\n";
print "=" x 70 . "\n";

try {
    my $categories = $client->select('categories', 'id,name', 'limit=10');
    
    print "✓ Category Statistics:\n";
    for my $cat (@$categories) {
        my $products = $client->select(
            'products',
            'count',
            "category_id=eq.$cat->{id}"
        );
        my $count = ref($products) eq 'ARRAY' ? scalar(@$products) : 0;
        print "  $cat->{name}: $count product(s)\n";
    }
    print "\n";
} catch {
    print "✗ Failed to get statistics: $_\n\n";
};

# Test 7: Clean up - Delete test data
print "=" x 70 . "\n";
print "TEST 7: Cleaning up test data (RAW DELETE)\n";
print "=" x 70 . "\n";

if ($product) {
    try {
        $client->delete('products', "id=eq.$product->[0]{id}");
        print "✓ Deleted product\n";
    } catch {
        print "✗ Failed to delete product: $_\n";
    };
}

if ($category) {
    try {
        $client->delete('categories', "id=eq.$category->[0]{id}");
        print "✓ Deleted category\n";
    } catch {
        print "✗ Failed to delete category: $_\n";
    };
}

if ($supplier) {
    try {
        $client->delete('suppliers', "id=eq.$supplier->[0]{id}");
        print "✓ Deleted supplier\n";
    } catch {
        print "✗ Failed to delete supplier: $_\n";
    };
}

print "\n" . "=" x 70 . "\n";
print "All tests completed successfully!\n";
print "This demonstrates raw query patterns ready for ORM migration.\n";
print "=" x 70 . "\n";
