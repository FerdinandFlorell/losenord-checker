======================================================================
PASSWORD CHECKER WIP 0.6 (password-checker.sh)
======================================================================

DESCRIPTION
This is a Bash script that checks whether a password has been compromised
by comparing it against the local rockyou.txt wordlist and the
Have I Been Pwned (HIBP) API.

SECURITY (k-Anonymity)
The password never leaves your computer. The script creates a SHA-1 hash
of the password locally and only sends the first 5 characters to the HIBP API.

PREREQUISITES
- Linux environment (e.g., Kali Linux)
- Tools: bash, curl, sha1sum, grep
- The rockyou.txt wordlist extracted to /usr/share/wordlists/rockyou.txt (IMPORTANT!)

INSTALLATION & USAGE
1. Extract rockyou.txt (if not already done):
   sudo gunzip /usr/share/wordlists/rockyou.txt.gz

2. Make the script executable:
   chmod +x password-checker.sh

3. Run the script:
   ./password-checker.sh

4. Enter the password you want to test (the input is not shown on screen)
   and press Enter.
======================================================================
