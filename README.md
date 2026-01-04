# CyberShield – Secure Vault & Device Monitor App

CyberShield is a Flutter-based security application designed to monitor basic device information and securely store sensitive notes inside an encrypted, biometrically protected vault. The app focuses on privacy, local security, and a clean user experience.

---

## Features

### Dashboard
- Displays device model and Android OS version
- Fetches and shows the user’s public IP address
- Expandable security tips section
- Dedicated “Open Secure Vault” button placed at the bottom for intentional access
- Global gradient background with a premium dark theme

### Secure Vault
- Vault access protected using biometric authentication or device PIN
- Vault automatically locks when the app is backgrounded
- Manual “Lock & Exit Vault” action
- Secrets stored locally using Hive
- AES encryption applied before saving any secret
- Encrypted text shown by default
- Decrypted content revealed only after biometric authentication
- Copy button available only after successful reveal
- Eye icon to toggle reveal and hide
- Title + secret structure for each entry
- Floating modal to add new secret notes

---

## Security Design
- No cloud storage; all data remains on the device
- Secrets are never stored in plain text
- Biometric authentication is required to:
  - Enter the vault
  - Reveal individual secrets
- Auto-lock prevents exposure when switching apps
- Clipboard access is restricted to decrypted content only

---

## Tech Stack
- Flutter (Material 3)
- Dart
- Provider (state management)
- Hive (local encrypted storage)
- local_auth (biometric authentication)
- encrypt (AES encryption)
- device_info_plus (device information)
- http (network requests)

---

## Project Structure

