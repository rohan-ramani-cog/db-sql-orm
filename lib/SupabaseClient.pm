package SupabaseClient;

use strict;
use warnings;
use LWP::UserAgent;
use JSON;
use HTTP::Request;
use FindBin;

# Load environment variables from .env file
sub _load_env {
    my $env_file = "$FindBin::Bin/.env";
    
    unless (-f $env_file) {
        die "Error: .env file not found at $env_file\n";
    }
    
    my %config;
    open my $fh, '<', $env_file or die "Cannot open $env_file: $!";
    while (my $line = <$fh>) {
        chomp $line;
        next if $line =~ /^\s*#/;
        next if $line =~ /^\s*$/;
        
        if ($line =~ /^\s*([^=]+?)\s*=\s*(.*)$/) {
            my ($key, $value) = ($1, $2);
            $key =~ s/^\s+|\s+$//g;
            $value =~ s/^\s+|\s+$//g;
            $config{$key} = $value;
        }
    }
    close $fh;
    
    return \%config;
}

sub new {
    my ($class) = @_;
    
    my $config = _load_env();
    
    die "SUPABASE_URL not set in .env file\n" unless $config->{SUPABASE_URL};
    die "SUPABASE_KEY not set in .env file\n" unless $config->{SUPABASE_KEY};
    
    my $self = {
        url => $config->{SUPABASE_URL},
        key => $config->{SUPABASE_KEY},
        ua  => LWP::UserAgent->new(timeout => 30),
    };
    
    return bless $self, $class;
}

sub execute_raw_sql {
    my ($self, $sql, $params) = @_;
    
    # Use Supabase RPC function to execute raw SQL
    # Note: This requires a database function to be created
    my $url = "$self->{url}/rest/v1/rpc/execute_sql";
    
    my $req = HTTP::Request->new(POST => $url);
    $req->header('apikey' => $self->{key});
    $req->header('Authorization' => "Bearer $self->{key}");
    $req->header('Content-Type' => 'application/json');
    $req->content(encode_json({ sql => $sql, params => $params || [] }));
    
    my $res = $self->{ua}->request($req);
    
    if ($res->is_success) {
        return decode_json($res->content);
    } else {
        die "SQL execution failed: " . $res->status_line . "\n" . $res->content;
    }
}

# Simplified query methods using REST API
sub select {
    my ($self, $table, $columns, $filter) = @_;
    
    $columns ||= '*';
    my $url = "$self->{url}/rest/v1/$table?select=$columns";
    $url .= "&$filter" if $filter;
    
    my $req = HTTP::Request->new(GET => $url);
    $req->header('apikey' => $self->{key});
    $req->header('Authorization' => "Bearer $self->{key}");
    
    my $res = $self->{ua}->request($req);
    
    if ($res->is_success) {
        return decode_json($res->content);
    } else {
        die "SELECT failed: " . $res->status_line;
    }
}

sub insert {
    my ($self, $table, $data) = @_;
    
    my $url = "$self->{url}/rest/v1/$table";
    
    my $req = HTTP::Request->new(POST => $url);
    $req->header('apikey' => $self->{key});
    $req->header('Authorization' => "Bearer $self->{key}");
    $req->header('Content-Type' => 'application/json');
    $req->header('Prefer' => 'return=representation');
    $req->content(encode_json($data));
    
    my $res = $self->{ua}->request($req);
    
    if ($res->is_success) {
        return decode_json($res->content);
    } else {
        die "INSERT failed: " . $res->status_line . "\n" . $res->content;
    }
}

sub update {
    my ($self, $table, $data, $filter) = @_;
    
    my $url = "$self->{url}/rest/v1/$table?$filter";
    
    my $req = HTTP::Request->new(PATCH => $url);
    $req->header('apikey' => $self->{key});
    $req->header('Authorization' => "Bearer $self->{key}");
    $req->header('Content-Type' => 'application/json');
    $req->header('Prefer' => 'return=representation');
    $req->content(encode_json($data));
    
    my $res = $self->{ua}->request($req);
    
    if ($res->is_success) {
        return decode_json($res->content);
    } else {
        die "UPDATE failed: " . $res->status_line;
    }
}

sub delete {
    my ($self, $table, $filter) = @_;
    
    my $url = "$self->{url}/rest/v1/$table?$filter";
    
    my $req = HTTP::Request->new(DELETE => $url);
    $req->header('apikey' => $self->{key});
    $req->header('Authorization' => "Bearer $self->{key}");
    
    my $res = $self->{ua}->request($req);
    
    return $res->is_success;
}

1;
