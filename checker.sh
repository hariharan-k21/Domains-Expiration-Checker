#!/bin/bash

# Script for Domain Expiration Checker
# Author: Hariharan K
# Date: 15-10-2025

INPUT_FILE="admin.txt"

echo "========================================="
echo "Script for Domain Expiration Checker"
echo "Author: Hariharan K"
echo "Date: 15-10-2025"
echo "========================================="
echo

# Check if 'whois' is installed, if not, install it
if ! command -v whois &> /dev/null; then
    echo "'whois' is not installed. Installing..."

    # Detect package manager and install whois
    if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y whois
    elif command -v yum &> /dev/null; then
        sudo yum install -y whois
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y whois
    elif command -v pacman &> /dev/null; then
        sudo pacman -Sy --noconfirm whois
    else
        echo "Package manager not found. Please install 'whois' manually."
        exit 1
    fi
else
    echo "'whois' is already installed."
fi

# Check if the input file exists
if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: File '$INPUT_FILE' not found."
    exit 1
fi

echo "Domain -- Expiration Date"
echo "=========================="

while IFS= read -r domain || [[ -n "$domain" ]]; do
    [[ -z "$domain" ]] && continue

    # Get expiration date
    expiration_raw=$(whois "$domain" | grep -iE 'Expiry Date|Expiration Date|paid-till|Renewal date' | head -n 1 | awk -F: '{print $2}' | xargs)

    if [[ -z "$expiration_raw" ]]; then
        echo "$domain -- Not Found"
    else
        # Extract date before 'T'
        raw_date=$(echo "$expiration_raw" | cut -d'T' -f1)

        # Convert YYYY-MM-DD to DD-MM-YYYY
        if [[ $raw_date =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]]; then
            yyyy=${BASH_REMATCH[1]}
            mm=${BASH_REMATCH[2]}
            dd=${BASH_REMATCH[3]}
            formatted_date="$dd-$mm-$yyyy"
        else
            # If date format unexpected, just print as is
            formatted_date="$raw_date"
        fi

        echo "$domain -- $formatted_date"
    fi
done < "$INPUT_FILE"
