#!/usr/bin/env bash
# CertShaker v0.1 – Prototype TLS scanner for firmware images
# ------------------------------------------------------------
# Requirements:
# - binwalk
# - grep, strings, file, find
# ------------------------------------------------------------

FIRMWARE="$1"

if [[ -z "$FIRMWARE" || ! -f "$FIRMWARE" ]]; then
    echo "Usage: $0 <firmware_image.bin>"
    exit 1
fi

# Create a working directory
WORKDIR="certshaker_scan_$(basename "$FIRMWARE" .bin)_$(date +%s)"
mkdir -p "$WORKDIR"

echo "[*] Extracting firmware with binwalk..."
binwalk -e "$FIRMWARE" -C "$WORKDIR" > "$WORKDIR/binwalk.log" 2>&1

# Locate extracted files
EXTRACTED_DIR=$(find "$WORKDIR" -type d -name "_*" | head -n 1)
if [[ -z "$EXTRACTED_DIR" ]]; then
    echo "[!] No extracted filesystem found."
    exit 1
fi
echo "[+] Firmware extracted to: $EXTRACTED_DIR"

# Search for TLS/SSL libraries
echo "[*] Searching for known TLS libraries (OpenSSL, mbedTLS, wolfSSL)..."
grep -rIaE "OpenSSL|mbedTLS|wolfSSL|TLSv|SSLv" "$EXTRACTED_DIR" \
    | tee "$WORKDIR/tls_libraries.log"

# Look for version strings
echo "[*] Extracting TLS version strings from binaries..."
find "$EXTRACTED_DIR" -type f -exec strings {} \; \
    | grep -E "OpenSSL [0-9]|TLSv[0-9]|SSLv[23]" \
    | sort -u | tee "$WORKDIR/tls_versions.log"

# Find hardcoded certificates
echo "[*] Scanning for embedded certificates..."
find "$EXTRACTED_DIR" -type f -exec grep -l "BEGIN CERTIFICATE" {} \; \
    | tee "$WORKDIR/cert_files.log"

# Print summary
echo "------------------------------------------------------------"
echo "[+] Scan complete. Key results:"
echo "  TLS library strings found:   $(wc -l < "$WORKDIR/tls_libraries.log")"
echo "  TLS version strings found:   $(wc -l < "$WORKDIR/tls_versions.log")"
echo "  Embedded cert files found:   $(wc -l < "$WORKDIR/cert_files.log")"
echo "------------------------------------------------------------"
echo "Results saved in: $WORKDIR"