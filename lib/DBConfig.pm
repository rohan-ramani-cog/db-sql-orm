package DBConfig;

use strict;
use warnings;
use DBI;
use Try::Tiny;
use FindBin;
use Data::Dumper;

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
        next if $line =~ /^\s*#/;  # Skip comments
        next if $line =~ /^\s*$/;  # Skip empty lines
        
        if ($line =~ /^\s*([^=]+?)\s*=\s*(.*)$/) {
            my ($key, $value) = ($1, $2);
            $key =~ s/^\s+|\s+$//g;    # Trim key
            $value =~ s/^\s+|\s+$//g;  # Trim value
            $config{$key} = $value;
            print STDERR "DEBUG _load_env: $key = $value\n" if $ENV{DEBUG};
        }
    }
    close $fh;
    
    print STDERR "DEBUG _load_env: Loaded " . (scalar keys %config) . " keys\n" if $ENV{DEBUG};
    
    return \%config;
}

sub new {
    my ($class) = @_;
    
    # Load configuration from .env file
    my $config = _load_env();
    
    if ($ENV{DEBUG}) {
        print STDERR "DEBUG new(): Full config dump:\n";
        print STDERR Dumper($config);
    }
    
    die "DB_HOST not set in .env file\n" unless $config->{DB_HOST};
    die "DB_PASSWORD not set in .env file\n" unless $config->{DB_PASSWORD};
    
    my $self = {
        host     => $config->{DB_HOST},
        port     => $config->{DB_PORT} || 5432,
        dbname   => $config->{DB_NAME} || 'postgres',
        user     => $config->{DB_USER} || 'postgres',
        password => $config->{DB_PASSWORD},
    };
    
    if ($ENV{DEBUG}) {
        print STDERR "DEBUG new(): self host='$self->{host}' port='$self->{port}' dbname='$self->{dbname}'\n";
    }
    
    return bless $self, $class;
}

sub get_connection {
    my ($self) = @_;
    
    my $dsn = sprintf(
        "dbi:Pg:host=%s;port=%s;dbname=%s;sslmode=require",
        $self->{host},
        $self->{port},
        $self->{dbname}
    );
    
    my $dbh;
    try {
        $dbh = DBI->connect(
            $dsn,
            $self->{user},
            $self->{password},
            {
                RaiseError => 1,
                AutoCommit => 1,
                PrintError => 0,
                pg_enable_utf8 => 1,
            }
        ) or die "Connection failed: " . DBI->errstr;
        
        print "✓ Successfully connected to Supabase database\n";
        print "  Host: $self->{host}\n";
        print "  Database: $self->{dbname}\n";
        print "  User: $self->{user}\n\n";
        
    } catch {
        die "Failed to connect to database: $_\n";
    };
    
    return $dbh;
}

sub disconnect {
    my ($self, $dbh) = @_;
    $dbh->disconnect if $dbh;
    print "\n✓ Database connection closed\n";
}

1;
