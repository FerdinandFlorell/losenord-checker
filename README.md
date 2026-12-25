# Password Checker (password-checker.sh)

A Bash script that checks whether a password has been compromised by comparing it against the local `rockyou.txt` wordlist and the Have I Been Pwned (HIBP) API.

**Status:** WIP 0.7

## Purpose and Goal

The purpose of this script is to help users quickly check whether a password appears in known password leaks before using it. Its goal is to provide a simple, local-first password check by comparing the entered password against the local `rockyou.txt` wordlist and the Have I Been Pwned (HIBP) breached-password database, while protecting the password with k-anonymity (only the first 5 characters of the SHA-1 hash are sent to the API).

## Script Logic (Flowchart)

```mermaid
flowchart TD
    A[Start] --> B[Prompt user for password - hidden input]
    B --> C{Password provided?}
    C -- No --> D[Print error and exit]
    C -- Yes --> E[Check local rockyou.txt]
    E --> F{rockyou.txt found?}
    F -- No --> G[Print info message and continue]
    F -- Yes --> H{Password found in rockyou.txt?}
    H -- Yes --> I[Print warning]
    H -- No --> J[Print OK]
    G --> K[Check Have I Been Pwned API]
    I --> K
    J --> K
    K --> L[Create uppercase SHA-1 hash locally]
    L --> M[Split hash into prefix 5 chars and suffix]
    M --> N[Query HIBP range API using prefix]
    N --> O{API response received?}
    O -- No --> P[Print error and exit]
    O -- Yes --> Q{Suffix found in response?}
    Q -- Yes --> R[Print compromised warning with breach count]
    Q -- No --> S[Print OK - not found]
    R --> T[End]
    S --> T
```

## System Requirements, Installation, and Usage

### System Requirements

- Kali Linux or Parrot OS (intended environment; the script warns if run on another OS/distribution)
- `bash`
- `curl`
- `sha1sum`
- `grep`
- `rockyou.txt` wordlist extracted to `/usr/share/wordlists/rockyou.txt` (important for the local check)

### Installation

1. Extract `rockyou.txt` (if it is still compressed):

   ```bash
   sudo gunzip /usr/share/wordlists/rockyou.txt.gz
   ```

2. Make the script executable:

   ```bash
   chmod +x password-checker.sh
   ```

### Usage

To use a custom wordlist, set the ROCKYOU_PATH environment variable:

```bash
ROCKYOU_PATH=/path/to/list ./password-checker.sh
```

Run the script interactively:

```bash
./password-checker.sh
```

When prompted, enter the password you want to test and press Enter. The password input is hidden and is not printed to the terminal.

Show help:

```bash
./password-checker.sh --help
```

Show version:

```bash
./password-checker.sh --version
```

## Flags / Options

The script supports the following command-line flags:

- `-h`, `--help` — Show usage/help text and exit.
- `-v`, `--version` — Show the script version and exit.

Notes:

- If no flag is provided, the script runs the normal interactive password check.
- The password is entered interactively via a hidden prompt and is never passed as a command-line argument, either to the script or to any external command (including the local wordlist check).
- The local wordlist path is configured inside the script via the `ROCKYOU_PATH` variable (default: `/usr/share/wordlists/rockyou.txt`).

## Screenshot / Example Run

Example terminal output from running the script:

```text
Enter password to check: 
--------------------------------------------------------------------------------------------
1. Checking against local rockyou.txt...
[WARNING!] Password found in rockyou.txt. Choose a different password!
--------------------------------------------------------------------------------------------
2. Checking against the Have I Been Pwned API...
[WARNING!] Password is compromised! It has appeared 2266677 times in breaches.
---------------------------------------------------------------------------------------------
```

## Disclaimer

This README was written with the assistance of an AI agent.

