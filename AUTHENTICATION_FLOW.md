# Authentication & Security Flow

## Password Storage

### How Passwords Are Stored

1. **User Signs Up:**
   - User enters email, name, and password
   - Password is sent to backend via HTTPS
   - Backend hashes password using **bcrypt** (industry standard)
   - Only the hash is stored in database, never the plain password
   - Hash looks like: `$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYqBwQ5Q5Qm`

2. **Password Hashing:**
   - Uses `passlib` with bcrypt algorithm
   - Automatically adds salt (unique per password)
   - One-way encryption (cannot be reversed)
   - Even if database is compromised, passwords cannot be recovered

3. **Database Storage:**
   - Stored in PostgreSQL `users` table
   - Column: `hashed_password` (String)
   - Never stores plain text passwords
   - Email is unique and indexed

## Cross-Device Login Flow

### How It Works

1. **First Device - Sign Up:**
   ```
   User → Enter email/password → Backend
   Backend → Hash password → Store in database
   Backend → Create JWT token → Send to app
   App → Store token securely → User logged in
   ```

2. **Same Device - Auto Login:**
   ```
   App opens → Check for stored token
   If token exists → Verify with backend
   If valid → Auto login (no password needed)
   If expired → Redirect to login
   ```

3. **Different Device - Login:**
   ```
   User → Enter email/password → Backend
   Backend → Verify password hash → Create JWT token
   Backend → Send token → App stores it
   App → User logged in
   ```

### Token System

- **JWT (JSON Web Token)** contains:
  - User ID
  - Email
  - Expiration time (default: 24 hours)
  - Signed with secret key

- **Token Storage:**
  - Mobile: Flutter Secure Storage (encrypted)
  - Sent with every API request in Authorization header
  - Backend validates token on each request

- **Token Expiration:**
  - Default: 24 hours
  - After expiration, user must login again
  - Token can be refreshed (not implemented yet)

## Security Measures

### Backend Security
- Passwords hashed with bcrypt (one-way)
- JWT tokens signed with secret key
- HTTPS required for all communication
- SQL injection prevention (SQLAlchemy ORM)
- Input validation (Pydantic schemas)

### Mobile Security
- Tokens stored in Flutter Secure Storage (encrypted)
- Biometric authentication option
- No passwords stored on device
- Secure API communication
- Token automatically cleared on logout

## Account Creation Flow

1. User opens app → Splash screen
2. First time → Onboarding screens
3. Sign up screen → Enter email, name, password
4. App sends to: `POST /v1/auth/signup`
5. Backend:
   - Checks if email exists
   - Hashes password with bcrypt
   - Creates user in database
   - Returns user info (no password)
6. App automatically logs in user
7. Token stored securely
8. User redirected to dashboard

## Login Flow

1. User enters email/password
2. App sends to: `POST /v1/auth/login`
3. Backend:
   - Finds user by email
   - Verifies password hash matches
   - Creates JWT token
   - Returns token
4. App stores token securely
5. App fetches user info: `GET /v1/auth/me`
6. User logged in → Dashboard

## Cross-Device Access

- Account is stored in backend database (PostgreSQL)
- Same email/password works on any device
- Each device gets its own JWT token
- Tokens are independent (logging out on one device doesn't affect others)
- All devices access same user data from backend

## Data Flow Diagram

```
Device 1                    Backend                    Device 2
   |                           |                          |
   |-- Signup (email/pass) -->|                          |
   |                           |-- Hash password          |
   |                           |-- Store in DB            |
   |<-- JWT Token ------------|                          |
   |-- Store token locally    |                          |
   |                           |                          |
   |                           |                          |
   |                           |<-- Login (email/pass) ---|
   |                           |-- Verify password        |
   |                           |-- Create JWT token       |
   |                           |-- Token ---------------->|
   |                           |                          |
   |-- API calls with token -->|                          |
   |                           |-- Validate token         |
   |                           |-- Return user data       |
   |<-- User data ------------|                          |
```

## Security Best Practices Implemented

1. **Password Hashing:** bcrypt with automatic salting
2. **Token-Based Auth:** JWT tokens, no session storage
3. **Secure Storage:** Encrypted local storage for tokens
4. **HTTPS:** All API communication encrypted
5. **Input Validation:** All inputs validated before processing
6. **Error Messages:** Generic errors (don't reveal if email exists)
7. **Token Expiration:** Tokens expire after 24 hours
8. **Biometric Option:** Additional device-level security

