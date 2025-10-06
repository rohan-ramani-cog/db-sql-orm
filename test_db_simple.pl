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

# Test 1: Count existing categories
print "=" x 60 . "\n";
print "TEST 1: Counting existing categories (RAW SQL SELECT)\n";
print "=" x 60 . "\n";

try {
    my $sql = q{ SELECT COUNT(*) as count FROM categories };
    my $sth = $dbh->prepare($sql);
    $sth->execute();
    my $row = $sth->fetchrow_hashref;
    print "✓ Found $row->{count} categories in database\n\n";
} catch {
    print "✗ Failed to count categories: $_\n\n";
};

# Test 2: List all categories
print "=" x 60 . "\n";
print "TEST 2: Listing categories (RAW SQL SELECT)\n";
print "=" x 60 . "\n";

try {
    my $sql = q{ SELECT id, name, description FROM categories LIMIT 5 };
    my $sth = $dbh->prepare($sql);
    $sth->execute();
    
    my $count = 0;
    while (my $row = $sth->fetchrow_hashref) {
        $count++;
        print "  $count. $row->{name}";
        print " - $row->{description}" if $row->{description};
        print "\n";
    }
    
    if ($count == 0) {
        print "  (No categories found)\n";
    }
    print "\n";
} catch {
    print "✗ Failed to list categories: $_\n\n";
};

# Test 3: Count products
print "=" x 60 . "\n";
print "TEST 3: Counting products with JOINs (RAW SQL)\n";
print "=" x 60 . "\n";

try {
    my $sql = q{
        SELECT 
            COUNT(*) as total_products,
            COUNT(DISTINCT category_id) as categories_used,
            COUNT(DISTINCT supplier_id) as suppliers_used
        FROM products
    };
    
    my $sth = $dbh->prepare($sql);
    $sth->execute();
    my $row = $sth->fetchrow_hashref;
    
    print "✓ Database Statistics:\n";
    print "  Total Products: $row->{total_products}\n";
    print "  Categories Used: $row->{categories_used}\n";
    print "  Suppliers Used: $row->{suppliers_used}\n\n";
} catch {
    print "✗ Failed to get product statistics: $_\n\n";
};

print "=" x 60 . "\n";
print "Connection test completed successfully!\n";
print "=" x 60 . "\n";

$config->disconnect($dbh);
