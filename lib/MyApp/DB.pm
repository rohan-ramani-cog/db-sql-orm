package MyApp::DB;
use strict;
use warnings;
use MyApp::Schema;
use FindBin;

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

sub connect {
    my $config = _load_env();
    
    die "DB_HOST not set in .env file\n" unless $config->{DB_HOST};
    die "DB_PASSWORD not set in .env file\n" unless $config->{DB_PASSWORD};
    
    my $dsn = sprintf(
        "dbi:Pg:host=%s;port=%s;dbname=%s;sslmode=require",
        $config->{DB_HOST},
        $config->{DB_PORT} || 5432,
        $config->{DB_NAME} || 'postgres'
    );
    
    return MyApp::Schema->connect(
        $dsn,
        $config->{DB_USER} || 'postgres',
        $config->{DB_PASSWORD},
        {
            RaiseError => 1,
            AutoCommit => 1,
            pg_enable_utf8 => 1,
        }
    );
}

1;
