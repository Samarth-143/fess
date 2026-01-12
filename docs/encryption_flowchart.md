# Encryption & Decryption Flowchart

```mermaid
graph TD
    A[User enters password] --> B[Generate random salt for file]
    B --> C[Derive key using PBKDF2(password, salt)]
    C --> D[Generate random nonce]
    D --> E[Encrypt file with AES-GCM (key, nonce)]
    E --> F[Get ciphertext + MAC]
    F --> G[Upload salt + nonce + MAC + ciphertext to Supabase]
    G -->|Download| H[Extract salt, nonce, MAC, ciphertext]
    H --> I[Derive key using PBKDF2(password, salt)]
    I --> J[Decrypt with AES-GCM (key, nonce, MAC)]
    J --> K[Get original file]
```

- All encryption/decryption is local.
- Only the user password and per-file salt can produce the correct key.
- Supabase only stores encrypted data and parameters (never the password or key).

> View this diagram with a Markdown viewer that supports Mermaid (e.g., VS Code with the Markdown Preview Mermaid Support extension).
