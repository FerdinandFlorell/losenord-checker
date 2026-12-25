#!/bin/bash

# Password Checker version 0.7
# By Ferdinand Florell
# Disclaimer: This script was improved with the assistance of an AI agent.
#
# Checks whether a password appears in the local rockyou.txt wordlist and/or
# the Have I Been Pwned (HIBP) Pwned Passwords database using k-anonymity.
# The password is never printed, stored, or sent in full.

# Script version shown by --version.
SCRIPT_VERSION="0.7"

# Default path to the local rockyou.txt wordlist.
ROCKYOU_PATH="${ROCKYOU_PATH:-/usr/share/wordlists/rockyou.txt}"

# Exit codes used by the script for controlled error handling.
EXIT_OK=0
EXIT_USAGE=1
EXIT_ENV=2
EXIT_INPUT=1
EXIT_NETWORK=3

# show_help prints usage information and explains available flags.
# This function is used by -h/--help and when invalid arguments are provided.
show_help() {
	cat <<'EOF'
Usage: ./password-checker.sh [OPTION]

Check whether a password has been compromised using:
1) a local rockyou.txt wordlist check
2) the Have I Been Pwned (HIBP) k-anonymity API check

Options:
  -h, --help     Show this help text and exit.
  -v, --version  Show script version and exit.

Notes:
  - The password is entered interactively and is not shown on screen.
  - The full password is never written to files or sent to HIBP.
EOF
}

# show_version prints the current script version.
# This function is used by -v/--version.
show_version() {
	echo "password-checker.sh version ${SCRIPT_VERSION}"
}

# error prints a clear error message to stderr.
# Arguments:
#   $1 - error message to display
error() {
	echo "Error: $1" >&2
}

# check_environment verifies the script is running in a supported environment.
# It checks the OS/distribution, required commands in PATH, and basic file readability.
# It warns (but continues) when the OS/distribution is not Kali Linux or Parrot OS.
check_environment() {
	# Verify the operating system/distribution and warn if it is not Kali Linux or Parrot OS.
	local os_name distro_id distro_name
	os_name="$(uname -s 2>/dev/null || true)"
	if [ "$os_name" != "Linux" ]; then
		echo "Warning: Unsupported operating system '${os_name:-unknown}'. This script is intended to run on Kali Linux or Parrot OS." >&2
	else
		# Read the distribution ID/name from /etc/os-release when available.
		distro_id=""
		distro_name=""
		if [ -r /etc/os-release ]; then
			distro_id="$(awk -F= '$1=="ID"{gsub(/"/,"",$2); print tolower($2); exit}' /etc/os-release 2>/dev/null || true)"
			distro_name="$(awk -F= '$1=="PRETTY_NAME"{sub(/^PRETTY_NAME=/,"",$0); gsub(/"/,"",$0); print $0; exit}' /etc/os-release 2>/dev/null || true)"
		fi

		case "$distro_id" in
			kali|parrot)
				;;
			*)
				echo "Warning: Unsupported Linux distribution '${distro_name:-${distro_id:-unknown}}'. This script is intended to run on Kali Linux or Parrot OS." >&2
				;;
		esac
	fi

	# Verify required commands are available in PATH before they are used.
	local cmd
	local missing_cmds=()
	for cmd in curl sha1sum grep awk cut tr; do
		if ! command -v "$cmd" >/dev/null 2>&1; then
			missing_cmds+=("$cmd")
		fi
	done

	if [ "${#missing_cmds[@]}" -gt 0 ]; then
		error "Missing required command(s): ${missing_cmds[*]}. Please install them and make sure they are available in PATH."
		exit "$EXIT_ENV"
	fi

	# Verify the rockyou.txt path is readable when it exists.
	# If it does not exist, the script can continue and report an informational message later.
	if [ -e "$ROCKYOU_PATH" ] && [ ! -r "$ROCKYOU_PATH" ]; then
		error "rockyou.txt exists at '$ROCKYOU_PATH' but is not readable. Check file permissions."
		exit "$EXIT_ENV"
	fi
}

# parse_args handles supported command-line flags and rejects invalid input.
# It supports --help/-h and --version/-v and exits on unknown arguments.
# Arguments:
#   $@ - command-line arguments passed to the script
parse_args() {
	# If no arguments are provided, continue with normal interactive execution.
	if [ "$#" -eq 0 ]; then
		return 0
	fi

	# Allow only one supported flag at a time for predictable behavior.
	if [ "$#" -gt 1 ]; then
		error "Too many arguments."
		echo "Use --help to see available options." >&2
		exit "$EXIT_USAGE"
	fi

	case "$1" in
		-h|--help)
			show_help
			exit "$EXIT_OK"
			;;
		-v|--version)
			show_version
			exit "$EXIT_OK"
			;;
		*)
			error "Unknown option '$1'."
			echo "Use --help to see available options." >&2
			exit "$EXIT_USAGE"
			;;
	esac
}

# read_password prompts the user for a password and validates the input.
# The password is read silently so it is not shown in the terminal.
# The value is stored in the global PASSWORD variable for later checks.
read_password() {
	# Read the password silently (input is not echoed to the terminal).
	if ! read -r -s -p "Enter password to check: " PASSWORD; then
		echo "" >&2
		error "Could not read password input."
		exit "$EXIT_INPUT"
	fi
	echo ""

	# Validate that a password was actually provided.
	if [ -z "${PASSWORD:-}" ]; then
		error "No password was provided."
		exit "$EXIT_INPUT"
	fi
}

# check_rockyou checks the provided password against the local rockyou.txt file.
# It reports whether the password was found, not found, or if the file is missing.
# This function does not store the password or write results to disk.
check_rockyou() {
	echo "--------------------------------------------------------------------------------------------"
	echo "1. Checking against local rockyou.txt..."

	# Check that the local wordlist exists before attempting to search it.
	if [ -f "$ROCKYOU_PATH" ]; then
		# Search for an exact line match without printing the matching password.
		# Feed the pattern via stdin so the plaintext password never appears in
		# grep's command line (/proc/<pid>/cmdline).
		if printf '%s\n' "$PASSWORD" | grep -Fxq -f - -- "$ROCKYOU_PATH"; then
			echo "[WARNING!] Password found in rockyou.txt. Choose a different password!"
		else
			echo "[OK] Password was not found in rockyou.txt."
		fi
	else
		echo "[INFO] Could not find rockyou.txt at: $ROCKYOU_PATH. Make sure rockyou.txt is in the right location!"
	fi
}

# check_hibp checks the password against the Have I Been Pwned range API.
# It uses k-anonymity by sending only the first 5 characters of the SHA-1 hash.
# The full password and full hash are never printed or sent.
check_hibp() {
	echo "--------------------------------------------------------------------------------------------"
	echo "2. Checking against the Have I Been Pwned API..."

	# Create a SHA-1 hash in uppercase (required by the HIBP API).
	local hash prefix suffix api_url response match count
	hash="$(printf '%s' "$PASSWORD" | sha1sum | awk '{print toupper($1)}')"

	# Split the hash into a prefix (first 5 chars) and suffix (the rest).
	prefix="${hash:0:5}"
	suffix="${hash:5}"

	# Fetch matching suffixes from HIBP using only the hash prefix.
	api_url="https://api.pwnedpasswords.com/range/${prefix}"
	if ! response="$(curl -fsS --max-time 15 "$api_url")"; then
		error "Could not reach Have I Been Pwned. Check your internet connection."
		exit "$EXIT_NETWORK"
	fi

	# Validate that the API returned data before searching for the suffix.
	if [ -z "$response" ]; then
		error "Received an empty response from Have I Been Pwned."
		exit "$EXIT_NETWORK"
	fi

	# Search for our suffix in the HIBP response (strip Windows line endings with tr).
	match="$(printf '%s\n' "$response" | tr -d '\r' | grep -i "^${suffix}:" || true)"

	if [ -n "$match" ]; then
		count="$(printf '%s\n' "$match" | head -n 1 | cut -d ':' -f2 | tr -d '[:space:]')"
		echo "[WARNING!] Password is compromised! It has appeared ${count} times in breaches."
	else
		echo "[OK] Password was not found in Have I Been Pwned."
	fi

	echo "---------------------------------------------------------------------------------------------"
}

# main is the entry point of the script.
# It parses arguments, verifies the environment, reads input, and runs checks.
main() {
	parse_args "$@"
	check_environment
	read_password
	check_rockyou
	check_hibp

	# Clear the plaintext password from the shell when finished.
	unset PASSWORD
}

# Run the main function with all command-line arguments.
main "$@"
