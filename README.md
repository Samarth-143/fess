# fess

A secure, cross-platform Flutter file storage app using Supabase.

## Features
- User login with username and password
- PBKDF2-based encryption for all files (AES-GCM)
- Per-file salt and key derivation
- File upload, download, and delete (Supabase Storage)
- File list with refresh, file size, and upload date
- Auto-login after first login (remembers user)
- Logout button
- Works on Android, Windows, Linux, and macOS (with file_picker support)

## Setup
1. **Flutter:** Install Flutter 3.10.4 or newer.
2. **Supabase:**
   - Create a Supabase project at https://supabase.com/
   - Get your project URL and anon/public key
   - Set these in your Dart code (see `main.dart`)
   - Create a storage bucket named `files`
3. **Dependencies:**
   - Run `flutter pub get`
   - Make sure `file_picker` is at least version 10.3.8
   - Make sure `android/app/src/main/AndroidManifest.xml` includes:
     ```xml
     <uses-permission android:name="android.permission.INTERNET"/>
     ```
4. **Build:**
   - For Android: `flutter build apk --release`
   - For desktop: `flutter run -d windows` (or `linux`, `macos`)

## Usage
- Login with your username and password
- Upload files (they are encrypted before upload)
- Download and open files (they are decrypted on your device)
- Refresh file list with the refresh button
- Logout with the logout button (top right)

## Security Notes
- Passwords and salts are never stored in plaintext in the cloud
- All encryption is local, using PBKDF2 and AES-GCM
- Credentials are stored locally for auto-login; logging out clears them

## Troubleshooting
- If you see network errors on Android, ensure the internet permission is set in the manifest
- If file uploads or downloads fail, check your Supabase project URL and keys
- If you update dependencies, run `flutter clean` and `flutter pub get`

---

For more info, see the [Flutter documentation](https://docs.flutter.dev/) and [Supabase docs](https://supabase.com/docs).
