package MyApp::Schema::Result::Product;

use strict;
use warnings;

use base 'DBIx::Class::Core';

__PACKAGE__->load_components(qw/InflateColumn::DateTime/);

__PACKAGE__->table('products');

__PACKAGE__->add_columns(
    id => {
        data_type         => 'uuid',
        is_nullable       => 0,
        is_auto_increment => 0,
    },
    name => {
        data_type   => 'text',
        is_nullable => 0,
    },
    description => {
        data_type   => 'text',
        is_nullable => 1,
    },
    sku => {
        data_type   => 'text',
        is_nullable => 0,
    },
    price => {
        data_type   => 'numeric',
        is_nullable => 1,
    },
    cost => {
        data_type   => 'numeric',
        is_nullable => 1,
    },
    category_id => {
        data_type      => 'uuid',
        is_nullable    => 1,
        is_foreign_key => 1,
    },
    supplier_id => {
        data_type      => 'uuid',
        is_nullable    => 1,
        is_foreign_key => 1,
    },
    created_at => {
        data_type     => 'timestamp',
        is_nullable   => 1,
        default_value => \'NOW()',
    },
    updated_at => {
        data_type     => 'timestamp',
        is_nullable   => 1,
        default_value => \'NOW()',
    },
);

__PACKAGE__->set_primary_key('id');

__PACKAGE__->add_unique_constraint(['sku']);

__PACKAGE__->belongs_to(
    category => 'MyApp::Schema::Result::Category',
    { 'foreign.id' => 'self.category_id' },
    { join_type => 'LEFT', on_delete => 'CASCADE' }
);

__PACKAGE__->belongs_to(
    supplier => 'MyApp::Schema::Result::Supplier',
    { 'foreign.id' => 'self.supplier_id' },
    { join_type => 'LEFT', on_delete => 'CASCADE' }
);

1;
