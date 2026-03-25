# fess

A secure, cross-platform Flutter file storage app using Supabase.

## Problem Statement
People who move between devices often need a simple way to store and retrieve personal files securely. Many options either expose data to the cloud unencrypted, are tied to a single platform, or add friction with complex setup. This project addresses the need for a lightweight, cross‑platform app that keeps files protected end‑to‑end while remaining easy to use.

## What We’re Building
We’re building a privacy‑first file vault that lets users upload, list, download, and delete files from any device. Files are encrypted locally before they leave the device and decrypted only on the user’s device after download. The goal is to provide a fast, minimal workflow for secure personal storage that works the same on mobile and desktop.

## Features

### Authentication & Security
- **User Login**: Username and password-based authentication with form validation
- **Local Credential Storage**: Uses SharedPreferences to save credentials locally for automatic login on subsequent app launches
- **Auto-Login**: Users are automatically authenticated on app start if credentials exist in local storage
- **Secure Logout**: Clears stored credentials, forcing re-login on next app launch

### Encryption & Key Management
- **PBKDF2 Key Derivation**: Derives cryptographic keys from user passwords using PBKDF2-SHA256 with 100,000 iterations for strong, salted key generation
- **AES-GCM 256-bit Encryption**: All files encrypted with AES-GCM (Galois/Counter Mode) with 256-bit keys for authenticated encryption
- **Per-File Salt**: Each file gets a unique, randomly generated 16-byte salt during encryption
- **Secure Nonce Generation**: Each encryption operation uses a unique, cryptographically secure 96-bit nonce
- **MAC Verification**: Message Authentication Codes are computed and verified during decryption to detect tampering
- **Local Encryption**: All encryption/decryption happens on the client device—the server never sees unencrypted data

### File Management
- **File Upload**: Select and upload files from device with automatic client-side encryption before cloud storage
- **File Download**: Retrieve encrypted files from cloud and automatically decrypt on device
- **File Listing**: Display all uploaded files with metadata including file size and last modified date
- **File Deletion**: Securely delete encrypted files from cloud storage
- **File Opening**: Download, decrypt, and open files with native applications
- **Manual Refresh**: Update file list from cloud storage on demand
- **File Picker Integration**: Cross-platform file selection UI using file_picker package

### Cross-Platform Support
- **Android**: Full mobile support with file picker and internet connectivity
- **Windows**: Desktop support with file picker and full encryption functionality
- **Linux**: Desktop support with encryption and file management
- **macOS**: Desktop support with encryption and file management

## Components

### 1. **Splash Page** (`splash_page.dart`)
- Initial app loading screen
- Displays app logo and branding
- Handles initial navigation logic

### 2. **Login Page** (`login_page.dart`)
- Form-based user authentication
- Username and password input with validation
- Auto-login detection on app startup
- Credential validation (minimum 6 characters for password)
- Error message display
- Loading indicator during login process
- Credentials saved to SharedPreferences upon successful login

### 3. **Home Page** (`home_page.dart`)
- Main application interface after login
- **File List Display**: Shows uploaded files with metadata (name, size, upload date)
- **Upload Button**: Opens file picker to select files for encryption and upload
- **Download/Open**: Allows getting files from storage, decrypting locally, and opening with native apps
- **Delete Button**: Removes files from cloud storage
- **Refresh Button**: Manually updates file list from Supabase
- **Logout Button**: Clears credentials and returns to login
- **Encryption Engine**: Implements PBKDF2 key derivation and AES-GCM encryption/decryption
- **Status Messages**: Displays upload, download, and error notifications to user

### 4. **File Picker Page** (`file_picker_page.dart`)
- Cross-platform file selection interface
- Integrates with device's native file browser
- Passes selected file path back to Home Page for encryption and upload

## Architecture & Data Flow

### Upload Flow
1. User selects file via File Picker
2. Home Page generates unique salt for the file
3. PBKDF2 derives encryption key from password + salt
4. AES-GCM encrypts file bytes with generated nonce
5. MAC is computed for integrity verification
6. Encrypted payload (salt + nonce + MAC + ciphertext) uploaded to Supabase Storage
7. File list refreshed in UI

### Download & Decryption Flow
1. User selects file to download from file list
2. Encrypted file bytes downloaded from Supabase
3. Salt, nonce, and MAC extracted from encrypted payload
4. Same PBKDF2 derivation creates key using stored salt
5. AES-GCM decryption verifies MAC and decrypts file
6. Decrypted file saved to device and opened with native application

## Dependencies & Libraries

### Core Framework
- **flutter**: SDK for cross-platform UI development
- **flutter_test**: Testing framework for Flutter

### Backend & Storage
- **supabase_flutter**: Firebase-like backend with PostgreSQL and file storage

### Encryption & Security
- **cryptography**: Modern cryptography library providing PBKDF2 and AES-GCM algorithms
- **encrypt**: Helper library for encryption operations

### File & Device Operations
- **file_picker**: Cross-platform file selection from device storage
- **open_file**: Opens files with native applications (PDF viewers, image galleries, etc.)
- **shared_preferences**: Local persistent storage for credentials and app state

### UI & UX
- **url_launcher**: Opens URLs and external applications
- **cupertino_icons**: iOS-style icons

### Development Tools
- **flutter_lints**: Linting rules for Dart code style and quality

## Setup

### Prerequisites
- **Flutter SDK**: Version 3.10.4 or newer
- **Dart SDK**: Included with Flutter (version 3.10.4+)
- **Development Environment**: Android Studio, Visual Studio Code, or Xcode
- **Supabase Account**: Free account at https://supabase.com/

### Step 1: Flutter Installation
1. Download Flutter from https://flutter.dev/docs/get-started/install
2. Add Flutter to your PATH environment variable
3. Run `flutter doctor` to verify installation and resolve any issues

### Step 2: Supabase Configuration
1. Create a new Supabase project at https://supabase.com/
2. Go to Project Settings and copy your:
   - Project URL (e.g., `https://jslkosrzunflhzukzjsq.supabase.co`)
   - Anon/Public Key
3. In `lib/main.dart`, update the Supabase initialization:
   ```dart
   await Supabase.initialize(
     url: 'YOUR_PROJECT_URL',
     anonKey: 'YOUR_ANON_KEY'
   );
   ```
4. In Supabase dashboard, create a storage bucket named `files`:
   - Go to Storage section
   - Click "New bucket"
   - Name it `files` and set appropriate access policies

### Step 3: Dependencies Installation
1. Navigate to project root directory
2. Run `flutter pub get` to download all dependencies
3. Verify dependencies:
   - `file_picker`: Version 10.3.8 or higher
   - `cryptography`: Required for PBKDF2 and AES-GCM
   - `supabase_flutter`: Version 2.3.4 or higher

### Step 4: Platform-Specific Configuration

#### Android
1. Ensure `android/app/src/main/AndroidManifest.xml` includes:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
   ```
2. Target API level 21 or higher in `android/app/build.gradle.kts`

#### Windows
1. Ensure Windows SDK is installed (via Visual Studio Build Tools)
2. Windows 10 or higher required
3. No additional permissions needed

#### macOS
1. Xcode 13 or higher required
2. macOS 10.14 or higher
3. CocoaPods must be installed

#### Linux
1. Linux development dependencies installed:
   ```bash
   sudo apt-get install clang cmake ninja-build pkg-config
   ```
2. GTK 3.0 or higher for UI rendering

### Step 5: Build & Run

#### Run in Development Mode
```bash
# Android emulator/device
flutter run -d android

# Windows desktop
flutter run -d windows

# macOS desktop
flutter run -d macos

# Linux desktop
flutter run -d linux

# iOS (requires macOS)
flutter run -d ios
```

#### Build Release APK (Android)
```bash
flutter build apk --release
```

#### Build Release App Bundle (Android Play Store)
```bash
flutter build appbundle --release
```

#### Build Windows Installer
```bash
flutter build windows --release
```

#### Build macOS App
```bash
flutter build macos --release
```

#### Build Linux Release
```bash
flutter build linux --release
```

## Usage

### First-Time Setup
1. Launch the app
2. Enter a username and password (minimum 6 characters for password)
3. Click "Login" button
4. Your credentials are saved locally for future sessions

### Uploading Files
1. From the home page, tap the **Upload** button (+ or upload icon)
2. Select "Choose File" from the file picker
3. Browse your device and select a file
4. The app encrypts the file with your password
5. File uploads to Supabase Storage
6. Success message confirms upload

### Downloading & Opening Files
1. In the file list, locate your file
2. Tap the **Download** or **Open** button
3. File is automatically decrypted using your password
4. Native app opens the decrypted file (PDF viewer, image gallery, etc.)
5. Decrypted file is stored in device's temp directory

### Viewing File Details
- File list shows:
  - **File Name**: Original encrypted filename
  - **File Size**: Size of encrypted file (larger than original due to encryption overhead)
  - **Upload Date**: When file was uploaded to cloud storage

### Deleting Files
1. In the file list, locate the file to delete
2. Tap the **Delete** button (trash icon)
3. File is removed from Supabase Storage immediately
4. File disappears from local file list

### Refreshing File List
1. Tap the **Refresh** button
2. App queries Supabase Storage for latest file list
3. Updates displayed files and metadata

### Logging Out
1. Tap the **Logout** button (usually top-right corner)
2. Your stored credentials are cleared
3. App returns to login screen
4. Next app launch requires re-entering credentials

## Security Notes

### Encryption Standards
- **Key Derivation**: PBKDF2-SHA256 with 100,000 iterations creates strong encryption keys from passwords
- **Encryption Algorithm**: AES-GCM (Galois/Counter Mode) provides both confidentiality and authenticity
- **Key Size**: 256-bit encryption keys provide military-grade security
- **Authentication**: MAC (Message Authentication Code) ensures file integrity and detects tampering

### Data Protection
- **No Plaintext Cloud Storage**: Passwords, salts, and file contents never sent unencrypted to servers
- **Client-Side Encryption**: All encryption/decryption happens locally on your device
- **Per-File Randomization**: Each file gets unique salt and nonce, preventing pattern analysis
- **Credential Storage**: Credentials stored in device's secure SharedPreferences (encrypted at OS level on most devices)

### Security Best Practices
1. **Strong Passwords**: Use at least 12 characters with mixed case, numbers, and symbols
2. **Unique Passwords**: Use different passwords for this app and other services
3. **Trust Your Device**: Ensure your device is secure—someone with device access can see decrypted files
4. **Regular Logout**: Log out when sharing device with others
5. **Update Regularly**: Keep Flutter and dependencies updated for security patches

### What This App Does NOT Provide
- End-to-end encryption between multiple users (single-user system)
- Protection from device compromise (encryption is client-side)
- Protection of credentials on a shared device
- Server-side encryption (files encrypted client-side only)

## Troubleshooting

### Installation & Setup Issues

**Q: `flutter doctor` shows errors**
- A: Install missing components:
  - Android SDK & NDK (Android development)
  - Xcode (macOS/iOS development)
  - Visual Studio Build Tools (Windows development)
  - Run `flutter doctor --verbose` for detailed guidance

**Q: Dependencies installation fails**
- A: Try these steps:
  ```bash
  flutter clean
  flutter pub get
  flutter pub upgrade
  ```

**Q: Supabase initialization fails**
- A: Verify:
  - Project URL and key are correct in `main.dart`
  - Internet connection is active
  - Supabase project is active (not paused)

### Runtime Issues

**Q: Login always shows error**
- A: Check:
  - Password meets minimum 6 character requirement
  - No leading/trailing spaces in credentials
  - Device has internet connection

**Q: Auto-login doesn't work**
- A: Causes and solutions:
  - Credentials not saved: May happen if first login failed
  - App storage cleared: Try logging in again to re-save
  - Device permissions: Check app permissions in Settings

**Q: File uploads fail**
- A: Verify:
  - Internet connection is stable
  - Supabase project URL and key are correct
  - `files` storage bucket exists in Supabase
  - Device has sufficient storage space
  - File is not locked by another app

**Q: Files won't download or decrypt**
- A: Check:
  - Using correct password (case-sensitive)
  - File wasn't corrupted during upload
  - File wasn't manually modified in cloud storage
  - Device has permission to access temporary files

**Q: "MAC/decrypt error" message**
- A: This indicates:
  - File was corrupted during transfer
  - Password is incorrect
  - File was modified after encryption
  - Try re-uploading the file

**Q: File list doesn't update**
- A: Try:
  - Tap Refresh button manually
  - Logout and login again
  - Check internet connection
  - Verify Supabase project is active

### Android-Specific Issues

**Q: Crashes on "Pick file" button**
- A: Ensure permissions in `AndroidManifest.xml`:
  ```xml
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
  ```

**Q: Network errors after build**
- A: Verify:
  - Internet permission added to manifest
  - App permissions granted in device Settings
  - Supabase URL doesn't have typos

**Q: Strange characters in file names**
- A: Some Android versions have file path encoding issues:
  - Try limiting filenames to ASCII characters
  - Avoid special symbols in file names

### Windows-Specific Issues

**Q: Missing Visual C++ Runtime errors**
- A: Install Visual Studio Build Tools or Runtime:
  - Download from Microsoft website
  - Or install full Visual Studio Community edition

**Q: File picker hangs or crashes**
- A: Update to `file_picker` 10.3.8 or newer:
  ```bash
  flutter pub upgrade file_picker
  ```

### macOS-Specific Issues

**Q: CocoaPods not installed**
- A: Install:
  ```bash
  sudo gem install cocoapods
  pod setup
  ```

**Q: Code signing errors**
- A: Check Xcode Team ID:
  1. Open `ios/Runner.xcworkspace` in Xcode
  2. Select Runner project
  3. Go to Signing & Capabilities
  4. Ensure correct team is selected

### Linux-Specific Issues

**Q: Missing development dependencies**
- A: Install required packages:
  ```bash
  sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev
  ```

**Q: GTK errors when running**
- A: Install GTK development libraries:
  ```bash
  sudo apt-get install libgtk-3-dev
  ```

### Performance Issues

**Q: App is slow or laggy**
- A: Try:
  - Close other running apps
  - Free up device storage
  - Restart the app
  - On older devices, reduce file size
  - Check device CPU/memory usage

**Q: Encryption takes forever for large files**
- A: Large files encrypt/decrypt correctly but take time:
  - PBKDF2 derivation: ~0.5 seconds
  - AES-GCM encryption: ~5MB per second
  - Network upload: Depends on connection speed
  - 100MB file may take 30+ seconds total

### General Troubleshooting Steps
1. **Restart the app**: Often resolves temporary issues
2. **Force stop & clear cache**:
   - Android Settings → Apps → Fess → Storage → Clear Cache
   - Don't select "Clear Data" (clears saved credentials)
3. **Reinstall the app**: Last resort after trying other steps
4. **Check logs**: Run with `flutter run -v` for detailed debug output
5. **Verify account**: Log out and log back in to refresh session

---

## Project Structure

```
fess/
├── lib/
│   ├── main.dart              # App initialization, Supabase config, theme setup
│   └── pages/
│       ├── splash_page.dart   # Initial loading screen
│       ├── login_page.dart    # Authentication UI, credential storage
│       ├── home_page.dart     # Main app interface, file management
│       └── file_picker_page.dart  # File selection interface
├── android/                   # Android-specific configuration
├── ios/                       # iOS-specific configuration
├── windows/                   # Windows desktop configuration
├── macos/                     # macOS desktop configuration
├── linux/                     # Linux desktop configuration
├── web/                       # Web configuration (future support)
├── pubspec.yaml              # Flutter dependencies and metadata
├── analysis_options.yaml     # Linting and analysis rules
└── README.md                 # This file
```

## Key Implementation Details

### Encryption Workflow
```
Password: "mySecurePassword123"
    ↓
Generate Random Salt (16 bytes)
    ↓
PBKDF2-SHA256 (100,000 iterations)
    ↓
Encryption Key (256 bits)
    ↓
Generate Random Nonce (96 bits)
    ↓
AES-GCM Encrypt File
    ↓
Output: [Salt + Nonce + MAC + Ciphertext]
```

### Data Storage Format
**Encrypted File Format:**
- Bytes 0-15: Salt (16 bytes)
- Bytes 16-27: Nonce (12 bytes)
- Bytes 28-43: MAC (16 bytes)
- Bytes 44+: Ciphertext (variable)

## API Reference

### Key Classes & Methods

#### `_HomePageState` (home_page.dart)
- **`_deriveKey(String password, List<int> salt)`**: Derives encryption key using PBKDF2
- **`_uploadFileToSupabase(String filePath)`**: Encrypts and uploads file to cloud
- **`_downloadFileFromSupabase(String fileName)`**: Downloads and decrypts file
- **`_openFileFromSupabase(String fileName)`**: Opens decrypted file with native app
- **`_deleteFileFromSupabase(String fileName)`**: Removes file from cloud storage
- **`_refreshFileList()`**: Updates file list from cloud

#### `_LoginPageState` (login_page.dart)
- **`_login()`**: Authenticates user and saves credentials
- **`_tryAutoLogin()`**: Attempts automatic login on app startup

### Supabase Integration
- **Endpoint**: `Supabase.instance.client.storage`
- **Bucket**: `files`
- **Operations**: Upload, download, list, delete encrypted files

### SharedPreferences Keys
- **`username`**: Stores username for auto-login
- **`password`**: Stores password for auto-login

## Environment Variables & Configuration

### Required Supabase Configuration
In `lib/main.dart`, set these before building:
```dart
const String SUPABASE_URL = 'https://your-project.supabase.co';
const String SUPABASE_ANON_KEY = 'your-anon-key';
```

### Encryption Constants (in home_page.dart)
- `_saltLength = 16` bytes
- `_iterations = 100000` (PBKDF2 iterations)
- PBKDF2 algorithm: HMAC-SHA256
- AES key size: 256 bits
- AES-GCM nonce size: 96 bits (12 bytes)

## Testing

Currently, the app includes a basic widget test. To run tests:
```bash
flutter test
```

For comprehensive testing, consider adding:
- Unit tests for encryption/decryption logic
- Widget tests for UI components
- Integration tests for file upload/download flows
- Security tests for vulnerability scanning

## Contributing

This is a personal project. For bug reports or feature suggestions, please create issues or contact the maintainer.

### Development Workflow
1. Create a feature branch from `main`
2. Make changes and test thoroughly
3. Ensure `flutter analyze` shows no errors
4. Test on multiple platforms if possible
5. Create a pull request with detailed description

### Code Style
- Follow Dart conventions and `pubspec.yaml` linting rules
- Use meaningful variable names
- Add comments for complex encryption logic
- Maintain consistent indentation (2 spaces)

## License

This project is provided as-is for educational and personal use.

## Security Disclaimer

While this app implements industry-standard encryption (PBKDF2 + AES-GCM), please note:
- This is not a professionally audited security application
- Use for personal, non-critical files
- Do not store extremely sensitive data (military secrets, private keys, etc.)
- If using in production, conduct professional security audit
- Keep Flutter and dependencies updated

## Support & Resources

- **Flutter Documentation**: https://flutter.dev/docs
- **Supabase Documentation**: https://supabase.com/docs
- **Cryptography Package**: https://pub.dev/packages/cryptography
- **File Picker Package**: https://pub.dev/packages/file_picker

---

**Last Updated**: January 2026
**Flutter Version**: 3.10.4+
**Dart Version**: 3.10.4+
