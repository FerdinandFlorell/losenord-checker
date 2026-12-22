#!/bin/bash

# Password Checker version 0.6
# By Ferdinand Florell

# Path to rockyou.txt (change this if the file is located elsewhere)
ROCKYOU_PATH="/usr/share/wordlists/rockyou.txt"

# Reads the password silently (it will not be shown while typing)
read -r -s -p "Enter password to check: " PASSWORD
echo ""

if [ -z "$PASSWORD" ]; then
	echo "Error: No password was provided."
	exit 1
fi

echo "--------------------------------------------------------------------------------------------"
echo "1. Checking against local rockyou.txt..."

if [ -f "$ROCKYOU_PATH" ]; then
	if grep -Fxq "$PASSWORD" "$ROCKYOU_PATH"; then
		echo "[WARNING!] Password found in rockyou.txt. Choose a different password!"
	else
		echo "[OK] Password was not found in rockyou.txt."
	fi
else
	echo "[INFO] Could not find rockyou.txt at: $ROCKYOU_PATH. Make sure rockyou.txt is in the right location!"
fi

echo "--------------------------------------------------------------------------------------------"
echo "2. Checking against the Have I Been Pwned API..."

# Creates a SHA-1 hash in uppercase (required by the HIBP API)
HASH=$(echo -n "$PASSWORD" | sha1sum | awk '{print toupper($1)}')

# Splits the hash into a prefix (first 5 chars) and suffix (the rest)
PREFIX=${HASH:0:5}
SUFFIX=${HASH:5}

# Fetches matching suffixes from HIBP
API_HOST="api.pwnedpasswords"
API_URL="https://${API_HOST}.com/range/${PREFIX}"
RESPONSE=$(curl -s "$API_URL")

if [ -z "$RESPONSE" ]; then
	echo "[ERROR] Could not reach Have I Been Pwned. Check your internet connection."
	exit 1
fi

# Searches for our suffix in the HIBP response (strip Windows line endings with tr)
MATCH=$(echo "$RESPONSE" | tr -d '\r' | grep -i "^$SUFFIX:")

if [ -n "$MATCH" ]; then
	COUNT=$(echo "$MATCH" | cut -d ':' -f2)
	echo "[WARNING!] Password is compromised! It has appeared $COUNT times in breaches."
else
	echo "[OK] Password was not found in Have I Been Pwned."
fi
echo "---------------------------------------------------------------------------------------------"
