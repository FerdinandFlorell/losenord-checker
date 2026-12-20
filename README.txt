======================================================================
LÖSENORDCHECKER WIP 0.5 (LösenordChecker.sh)
======================================================================

BESKRIVNING
Detta är ett Bash-skript som kontrollerar om ett lösenord är komprometterat genom 
att jämföra det mot den lokala ordlistan rockyou.txt samt Have I Been 
Pwned (HIBP) API.

SÄKERHET (k-Anonymity)
Lösenord lämnar aldrig din datorn. Skriptet skapar en SHA-1-hash av 
lösenordet lokalt och skickar endast de 5 första tecknen till HIBP API.

FÖRUTSÄTTNINGAR
- Linux-miljö (t.ex. Kali Linux)
- Verktyg: bash, curl, sha1sum, grep
- Ordlistan rockyou.txt uppackad i /usr/share/wordlists/rockyou.txt (VIKTIGT!)

INSTALLATION & ANVÄNDNING
1. Packa upp rockyou.txt (om det inte redan är gjort):
   sudo gunzip /usr/share/wordlists/rockyou.txt.gz

2. Gör skriptet körbart:
   chmod +x LösenordChecker.sh

3. Kör skriptet:
   ./LösenordChecker.sh

4. Skriv in det lösenord du vill testa (texten visas inte på skärmen) 
   och tryck på Enter.
======================================================================
