#!/bin/bash

echo "Starting PERL Raw Query Pattern Demo..."
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Error: .env file not found!"
    echo "Please copy .env.example to .env and configure your Supabase credentials."
    echo ""
    echo "Run: cp .env.example .env"
    echo "Then edit .env with your Supabase connection details."
    exit 1
fi

# Check if Perl is installed
if ! command -v perl &> /dev/null; then
    echo "Error: Perl is not installed!"
    echo "Please install Perl 5.x"
    exit 1
fi

# Run the Supabase API test script
perl test_supabase_api.pl
