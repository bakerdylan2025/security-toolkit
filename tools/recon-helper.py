#!/usr/bin/env python3
"""
Recon Helper - Lightweight Python-based reconnaissance tool
Works on any platform with Python 3
"""

import socket
import sys
import urllib.request
import urllib.error
import ssl
import json
from urllib.parse import urlparse

def check_subdomain(domain):
    """Check if subdomain exists via DNS lookup"""
    try:
        socket.gethostbyname(domain)
        return True
    except socket.gaierror:
        return False

def check_http(url):
    """Check if URL is accessible via HTTP/HTTPS"""
    try:
        # Create SSL context that doesn't verify certificates
        ctx = ssl.create_default_context()
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE

        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        response = urllib.request.urlopen(req, timeout=5, context=ctx)
        return {
            'status': response.status,
            'url': response.url,
            'headers': dict(response.headers),
            'accessible': True
        }
    except Exception as e:
        return {
            'accessible': False,
            'error': str(e)
        }

def enumerate_subdomains(domain, wordlist):
    """Enumerate subdomains using a wordlist"""
    found = []
    with open(wordlist, 'r') as f:
        for line in f:
            subdomain = line.strip()
            if not subdomain:
                continue

            full_domain = f"{subdomain}.{domain}"
            if check_subdomain(full_domain):
                found.append(full_domain)
                print(f"[+] Found: {full_domain}")

    return found

def check_live_hosts(subdomains_file):
    """Check which subdomains are live via HTTP/HTTPS"""
    live = []

    with open(subdomains_file, 'r') as f:
        for line in f:
            domain = line.strip()
            if not domain:
                continue

            # Try HTTPS first
            https_url = f"https://{domain}"
            result = check_http(https_url)
            if result['accessible']:
                live.append(https_url)
                print(f"[+] Live (HTTPS): {https_url}")
                continue

            # Try HTTP
            http_url = f"http://{domain}"
            result = check_http(http_url)
            if result['accessible']:
                live.append(http_url)
                print(f"[+] Live (HTTP): {http_url}")

    return live

def main():
    if len(sys.argv) < 2:
        print("Usage:")
        print(f"  {sys.argv[0]} subdomain <domain> <wordlist>")
        print(f"  {sys.argv[0]} probe <subdomains_file>")
        print(f"  {sys.argv[0]} check <url>")
        sys.exit(1)

    command = sys.argv[1]

    if command == "subdomain":
        if len(sys.argv) < 4:
            print("Usage: subdomain <domain> <wordlist>")
            sys.exit(1)

        domain = sys.argv[2]
        wordlist = sys.argv[3]

        print(f"[*] Enumerating subdomains for {domain}")
        found = enumerate_subdomains(domain, wordlist)
        print(f"\n[*] Found {len(found)} subdomains")

    elif command == "probe":
        if len(sys.argv) < 3:
            print("Usage: probe <subdomains_file>")
            sys.exit(1)

        subdomains_file = sys.argv[2]

        print(f"[*] Probing subdomains from {subdomains_file}")
        live = check_live_hosts(subdomains_file)
        print(f"\n[*] Found {len(live)} live hosts")

    elif command == "check":
        if len(sys.argv) < 3:
            print("Usage: check <url>")
            sys.exit(1)

        url = sys.argv[2]

        print(f"[*] Checking {url}")
        result = check_http(url)
        print(json.dumps(result, indent=2))

    else:
        print(f"Unknown command: {command}")
        sys.exit(1)

if __name__ == "__main__":
    main()
