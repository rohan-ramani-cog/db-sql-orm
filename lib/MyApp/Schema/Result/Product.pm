package MyApp::Schema::Result::Product;
use strict;
use warnings;
use base 'DBIx::Class::Core';

__PACKAGE__->table('products');

__PACKAGE__->add_columns(
    'id' => {
        data_type => 'uuid',
        is_nullable => 0,
    },
    'name' => {
        data_type => 'text',
        is_nullable => 0,
    },
    'description' => {
        data_type => 'text',
        is_nullable => 1,
    },
    'sku' => {
        data_type => 'text',
        is_nullable => 0,
    },
    'price' => {
        data_type => 'numeric',
        is_nullable => 0,
    },
    'cost' => {
        data_type => 'numeric',
        is_nullable => 0,
    },
    'category_id' => {
        data_type => 'uuid',
        is_nullable => 0,
        is_foreign_key => 1,
    },
    'supplier_id' => {
        data_type => 'uuid',
        is_nullable => 0,
        is_foreign_key => 1,
    },
    'created_at' => {
        data_type => 'timestamp',
        is_nullable => 1,
    },
    'updated_at' => {
        data_type => 'timestamp',
        is_nullable => 1,
    },
);

__PACKAGE__->set_primary_key('id');
__PACKAGE__->add_unique_constraint('products_sku_key' => ['sku']);

__PACKAGE__->belongs_to(
    'category',
    'MyApp::Schema::Result::Category',
    { 'foreign.id' => 'self.category_id' },
);

__PACKAGE__->belongs_to(
    'supplier',
    'MyApp::Schema::Result::Supplier',
    { 'foreign.id' => 'self.supplier_id' },
);

1;
