# dns_trace
Trace a domain's full DNS path# dns_trace.sh

A bash script that traces the full DNS path for a domain - from registrar all the way down to the actual web hosting provider - and prints a clean, readable report.

Useful when a domain's registrar (e.g. GoDaddy), DNS host (e.g. DigiCert DNS / a vanity nameserver), and web host (e.g. SiteGround) are all different companies, and you want to see exactly how the pieces connect.

## What it does

The script runs a series of `dig` and `whois` lookups and organizes them into sections:

1. **Registrar + registered nameservers** - pulls registrar info and the nameservers on file via WHOIS.
2. **Full delegation trace** - runs `dig +trace` to show every hop DNS takes: root servers → TLD servers → your domain's authoritative nameservers.
3. **Authoritative NS records** - asks the zone itself which nameservers it's using (useful for spotting "vanity" nameservers that mask the real DNS provider).
4. **A record(s)** - shows the IP address(es) the domain resolves to.
5. **WWW subdomain** - resolves the `www` record separately.
6. **Hosting provider lookup** - runs WHOIS on each resolved IP to identify the actual hosting company (e.g. SiteGround), regardless of what the nameservers are branded as.
7. **MX records** - shows where mail is routed, in case it's hosted separately from the website.

The report ends with a short summary explaining what to look for in each section.

## Requirements

- `dig` (part of the `dnsutils` / `bind-tools` package)
- `whois`

Install on Debian/Ubuntu:
```bash
sudo apt install dnsutils whois
```

Install on macOS (via Homebrew):
```bash
brew install bind whois
```

Windows users: run the script inside WSL (Windows Subsystem for Linux).

## Installation

Download the script directly from this repo:

```bash
curl -O https://raw.githubusercontent.com/bosuch/dns_trace/main/dns_trace.sh
chmod +x dns_trace.sh
```

## Usage

Run it against any domain:

```bash
./dns_trace.sh example.com
```

If no domain is given, it defaults to `billosuch.com`:

```bash
./dns_trace.sh
```

### One-liner (download + run without saving)

```bash
curl -sL https://raw.githubusercontent.com/bosuch/dns_trace/main/dns_trace.sh | bash -s example.com
```

Note: piping directly to `bash` runs the script immediately without letting you inspect it first. Fine for your own trusted scripts, but worth avoiding as a general habit with scripts from other sources.

## Example output sections

```
[1] REGISTRAR + REGISTERED NAMESERVERS (from WHOIS)
------------------------------------------------------------
...

[6] HOSTING PROVIDER LOOKUP (whois on each resolved IP)
------------------------------------------------------------
>> IP: 123.45.67.89
OrgName: Example Hosting Provider
...
```

## License

Feel free to use, modify, and share.

