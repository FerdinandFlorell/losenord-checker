# Password Checker (password-checker.sh)

A Bash script that checks whether a password has been compromised by comparing it against a local wordlist (default: `rockyou.txt`) and, unless offline mode is enabled, the Have I Been Pwned (HIBP) API.

**Status:** v1.0

## Purpose and Goal

The purpose of this script is to help users quickly check whether a password appears in known password leaks before using it. Its goal is to provide a simple, local-first password check by comparing the entered password against a configurable local wordlist and the Have I Been Pwned (HIBP) breached-password database, while protecting the password with k-anonymity (only the first 5 characters of the SHA-1 hash are sent to the API). Offline mode lets the user skip the only outbound network call entirely.

## Script Logic (Flowchart)

```mermaid
flowchart TD
    A[Start] --> B[Parse flags: -w/--wordlist, --offline, -h, -v]
    B --> C[Check environment and required commands]
    C --> D[Prompt user for password - hidden input]
    D --> E{Password provided?}
    E -- No --> F[Print error and exit]
    E -- Yes --> G[Check local wordlist -w or ROCKYOU_PATH or default]
    G --> H{Wordlist found?}
    H -- No --> I[Print info message]
    H -- Yes --> J{Password found in wordlist?}
    J -- Yes --> K[Print warning]
    J -- No --> L[Print OK]
    I --> M{Offline mode enabled?}
    K --> M
    L --> M
    M -- Yes --> N[Skip HIBP API check]
    N --> Z[End]
    M -- No --> O[Create uppercase SHA-1 hash locally]
    O --> P[Split hash into prefix 5 chars and suffix]
    P --> Q[Query HIBP range API using prefix]
    Q --> R{API response received?}
    R -- No --> S[Print error and exit]
    R -- Yes --> T{Suffix found in response?}
    T -- Yes --> U[Print compromised warning with breach count]
    T -- No --> V[Print OK - not found]
    U --> Z
    V --> Z
```

## System Requirements, Installation, and Usage

### System Requirements

- Kali Linux or Parrot OS (intended environment; the script warns if run on another OS/distribution)
- `bash`
- `grep`
- `awk`
- `cut`
- `tr`
- `sha1sum`
- `curl` (only required for the HIBP API check; not needed with `--offline`)
- `rockyou.txt` wordlist extracted to `/usr/share/wordlists/rockyou.txt` (default for the local check; can be changed with `-w`/`--wordlist` or `ROCKYOU_PATH`)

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

Run the script interactively (both local wordlist and HIBP API checks):

```bash
./password-checker.sh
```

Use a custom wordlist with `-w` / `--wordlist` (takes precedence over `ROCKYOU_PATH`), and/or run offline with no HIBP API request:

```bash
./password-checker.sh -w /path/to/list
./password-checker.sh --offline
./password-checker.sh -w /path/to/list --offline
```

Alternatively, set the `ROCKYOU_PATH` environment variable for a custom wordlist:

```bash
ROCKYOU_PATH=/path/to/list ./password-checker.sh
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

The script supports the following command-line flags (they can be combined):

- `-h`, `--help` — Show usage/help text and exit.
- `-v`, `--version` — Show the script version and exit.
- `-w`, `--wordlist PATH` — Use a custom local wordlist (overrides `ROCKYOU_PATH`).
- `--offline` (alias `--skip-hibp`) — Run only the local wordlist check; make no request to the HIBP API.

Notes:

- If no flag is provided, the script runs the normal interactive password check (local wordlist + HIBP).
- Wordlist selection order: `-w`/`--wordlist PATH` → `ROCKYOU_PATH` → `/usr/share/wordlists/rockyou.txt`.
- With `--offline`, the script makes no outbound network calls and does not require `curl` in `PATH`.
- The password is entered interactively via a hidden prompt and is never passed as a command-line argument, either to the script or to any external command (including the local wordlist check).
- The full password is never written to files, printed, or sent to HIBP; the HIBP check remains k-anonymous.

## Screenshot / Example Run

Example terminal output from running the script:

```text
Enter password to check: 
--------------------------------------------------------------------------------------------
1. Checking against local wordlist (/usr/share/wordlists/rockyou.txt)...
[WARNING!] Password found in wordlist. Choose a different password!
--------------------------------------------------------------------------------------------
2. Checking against the Have I Been Pwned API...
[WARNING!] Password is compromised! It has appeared 2266677 times in breaches.
---------------------------------------------------------------------------------------------
```

Example with `--offline`:

```text
Enter password to check: 
--------------------------------------------------------------------------------------------
1. Checking against local wordlist (/path/to/list)...
[OK] Password was not found in wordlist.
--------------------------------------------------------------------------------------------
2. Skipping Have I Been Pwned API check (offline mode).
---------------------------------------------------------------------------------------------
```

## Disclaimer

This README was written with the assistance of an AI agent.
