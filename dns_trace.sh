#!/usr/bin/env bash
#
# dns_trace.sh — Trace a domain's full DNS path:
#   Registrar -> Delegation chain (root -> TLD -> authoritative) ->
#   Zone's own NS/A records -> Hosting provider (via IP whois)
#
# Usage:
#   ./dns_trace.sh foutsestatelaw.com
#   ./dns_trace.sh                # defaults to foutsestatelaw.com
#
# Requires: dig, whois  (install on macOS: brew install bind whois)
#                       (install on Debian/Ubuntu: sudo apt install dnsutils whois)

set -uo pipefail

DOMAIN="${1:-foutsestatelaw.com}"
SEP="------------------------------------------------------------"

command -v dig >/dev/null 2>&1 || { echo "Error: 'dig' not found. Install dnsutils/bind-tools."; exit 1; }
command -v whois >/dev/null 2>&1 || { echo "Error: 'whois' not found. Install whois."; exit 1; }

echo "$SEP"
echo "DNS TRACE REPORT FOR: $DOMAIN"
echo "Generated: $(date)"
echo "$SEP"

echo
echo "[1] REGISTRAR + REGISTERED NAMESERVERS (from WHOIS)"
echo "$SEP"
whois "$DOMAIN" 2>/dev/null | grep -iE "registrar:|name server|nameserver|whois server" | sort -u
echo

echo "[2] FULL DELEGATION TRACE (root -> TLD -> authoritative)"
echo "$SEP"
dig +trace +nodnssec "$DOMAIN" 2>/dev/null
echo

echo "[3] WHAT THE AUTHORITATIVE ZONE SAYS ABOUT ITSELF (NS records)"
echo "$SEP"
dig NS "$DOMAIN" +short
echo

echo "[4] A RECORD(S) — WHERE THE WEBSITE ACTUALLY POINTS"
echo "$SEP"
A_RECORDS=$(dig A "$DOMAIN" +short)
echo "$A_RECORDS"
echo

echo "[5] WWW SUBDOMAIN A/CNAME RECORD"
echo "$SEP"
dig www."$DOMAIN" +short
echo

echo "[6] HOSTING PROVIDER LOOKUP (whois on each resolved IP)"
echo "$SEP"
if [ -z "$A_RECORDS" ]; then
    echo "No A records found to look up."
else
    while IFS= read -r ip; do
        # Skip non-IP lines (e.g. if A record is actually a CNAME chain)
        if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            echo ">> IP: $ip"
            whois "$ip" 2>/dev/null | grep -iE "orgname|org-name|netname|organization|descr" | sort -u
            echo
        fi
    done <<< "$A_RECORDS"
fi

echo "[7] MAIL (MX) RECORDS — in case mail is hosted elsewhere too"
echo "$SEP"
dig MX "$DOMAIN" +short
echo

echo "$SEP"
echo "DONE. Summary of what to look for:"
echo " - Section 1 shows who you'd contact at the registrar (GoDaddy)."
echo " - Section 2 shows every hop DNS takes to find your nameservers."
echo " - Section 3 confirms which nameservers the zone itself is using"
echo "   (these may be 'vanity' names that mask the real DNS host)."
echo " - Section 4/6 show the real web host (e.g. SiteGround) via IP ownership."
echo "$SEP"
