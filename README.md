# 🧂 CertShaker

**CertShaker** is a firmware forensics tool designed to extract and analyze TLS certificates, private keys, and embedded trust anchors from binary images. Whether you're investigating supply chain security, legacy TLS usage, or potential CVEs, CertShaker gives you the leverage to *shake loose the secrets*.

---

## 🕵️‍♂️ What It Does

- Scans extracted firmware directories for:
  - `*.pem`, `*.crt`, `*.key`, `*.der`, `*.cer` files
  - TLS-related strings inside binaries
- Identifies OpenSSL and TLS library versions
- Flags use of deprecated protocols (e.g., TLS 1.0, SSLv3)
- Optionally fingerprints certs for reuse detection (via Censys/Shodan)
- Useful for CVE research and embedded systems audit

---

## 📦 Example Case: Xfinity xFi Pod

📍 *Firmware analyzed:* `xfi_pod_firmware-read1_1753969220.bin`

**Findings:**
- 📜 `auth.pem`, `upload.pem`, `awsca.pem` found in plaintext
- 🧪 TLS 1.0 still negotiated (`OpenSSL 1.0.2k`, built 2017)
- 🧯 Certs embedded in a 2025-era device, likely reused across units
- ❗ Possible hardcoded trust chain + identity impersonation vector

**CVE Investigation Ongoing**

---

## 🧰 Requirements
- `binwalk`
- `grep`, `find`, `strings`, `openssl`
- (Optional) Shodan/Censys API keys for cert reuse analysis

---

## 🚀 Usage

```bash
# Run CertShaker scan
./shake.sh <firmware_image.bin>
```

CertShaker will:
- Recursively scan for `.pem`, `.crt`, `.key` files
- Extract TLS fingerprints and protocol hints
- Output suspected credential paths and versions

---

## 🔍 Output Example

```
[+] Found PEM: ./squashfs-root/certs/auth.pem
[+] Found PEM: ./squashfs-root/certs/upload.pem
[+] Found PEM: ./squashfs-root/certs/awsca.pem
[*] OpenSSL version detected: 1.0.2k (Jan 26 2017)
[*] TLSv1.0 enabled — weak protocol in use
```

---

## 🛡️ Ethical Use Notice

**CertShaker is for research and disclosure purposes only.**  
Do not attempt to exploit or impersonate infrastructure without permission.  
Use this tool to **help secure** embedded devices — not to break them.

---

## 📜 License

MIT License — use freely, attribute kindly.

---

## 🧠 TODO

- [ ] Add automated cert fingerprint search via Censys
- [ ] Match OpenSSL versions to known CVEs
- [ ] Integrate Ghidra string scanning plugin
- [ ] Auto-generate disclosure templates (Markdown → CVE)

---

## 🧙‍♂️ Author
Built by researchers and weirdos 
