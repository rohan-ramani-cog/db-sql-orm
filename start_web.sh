#!/bin/bash

echo "Starting PERL Product Management Web UI..."
echo ""
echo "🌐 Opening browser at http://localhost:3000"
echo "📊 Access the web interface to manage products, categories, and suppliers"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Error: .env file not found!"
    echo "Please ensure .env is configured with your Supabase credentials."
    exit 1
fi

# Check if Perl is installed
if ! command -v perl &> /dev/null; then
    echo "Error: Perl is not installed!"
    exit 1
fi

# Start the Mojolicious app
perl app.pl daemon -l http://*:3000
