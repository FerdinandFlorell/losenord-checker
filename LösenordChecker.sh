#!/bin/bash

#Här är sökvagen till rockyou.txt (behövs ändras om användaren har lagt den någon annan stans)
ROCKYOU_PATH="/usr/share/wordlists/rockyou.txt"

#Här läser vi in lösen ordet, kommer inte synas när du skriver det
read -r -s -p "Ange lösenord att kontrollera " PASSWORD
echo ""

if [ -z "$PASSWORD" ]; then
	echo "Fel: Inget Lösenord angavs."
	exit 1
fi

echo "--------------------------------------------------------------------------------------------"
echo "1. Kontrollerar mot lokal rockyou.txt..."

if [ -f "$ROCKYOU_PATH" ]; then
	if grep -Fxq "$PASSWORD" "$ROCKYOU_PATH"; then
		echo "[VARNING!] Lösenordet hittades i rockyou.txt, välj ett annat lösenord!"
	else
		echo "[OK] Lösenordet hittades inte i rockyou.txt."
	fi
else
echo "[INFO] Kunde inte hitta rockyou.txt på: $ROCKYOU_PATH, kolla att rockyou.txt ligger rätt!"
fi

echo "--------------------------------------------------------------------------------------------"
echo "2. Kontrollerar mot Have I Been Pwned API..."

#Här skapar vi en SHA-1 hash i versaler (krävs för HIBP API)
HASH=$(echo -n "$PASSWORD" | sha1sum | awk '{print toupper($1)}')

#Här delar vi upp hashen i prefix (första 5) och suffix (resten)
PREFIX=${HASH:0:5}
SUFFIX=${HASH:5}

#Här hämtar vi matchande suffix från HIBP
API_HOST="api.pwnedpasswords"
API_URL="https://${API_HOST}.com/range/${PREFIX}"
RESPONSE=$(curl -s "$API_URL")

if [ -z "$RESPONSE" ]; then
	echo "[FEL] Kunde inte nå Have I Been Pwned. Kontrollera internetanslutningen."
	exit 1
fi

#Här söker vi efter vårt suffix i svaret från HIBP (rensar bort Windows radbrytningar med tr)
MATCH=$(echo "$RESPONSE" | tr -d '\r' | grep -i "^$SUFFIX:")

if [ -n "$MATCH" ]; then
	COUNT=$(echo "$MATCH" | cut -d ':' -f2)
	echo "[VARNING!] Lösenordet är komprometterat! Det har läckt $COUNT gånger."
else
	echo "[OK] Lösenordet hittades inte hos Have I Been Pwned."
fi
echo "---------------------------------------------------------------------------------------------"
