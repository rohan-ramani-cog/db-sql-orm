package MyApp::Schema::Result::Supplier;

use strict;
use warnings;

use base 'DBIx::Class::Core';

__PACKAGE__->load_components(qw/InflateColumn::DateTime/);

__PACKAGE__->table('suppliers');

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
    contact_name => {
        data_type   => 'text',
        is_nullable => 1,
    },
    email => {
        data_type   => 'text',
        is_nullable => 1,
    },
    phone => {
        data_type   => 'text',
        is_nullable => 1,
    },
    address => {
        data_type   => 'text',
        is_nullable => 1,
    },
    city => {
        data_type   => 'text',
        is_nullable => 1,
    },
    state => {
        data_type   => 'text',
        is_nullable => 1,
    },
    zip_code => {
        data_type   => 'text',
        is_nullable => 1,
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

__PACKAGE__->has_many(
    products => 'MyApp::Schema::Result::Product',
    { 'foreign.supplier_id' => 'self.id' }
);

1;
