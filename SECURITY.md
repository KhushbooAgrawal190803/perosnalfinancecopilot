# Security Implementation

## Password Storage

### Backend Implementation

**Location:** `backend/app/core/security.py`

**Method:** bcrypt hashing with automatic salting

```python
# Password hashing
hashed_password = get_password_hash(password)  # Uses bcrypt
# Stored in database as: $2b$12$... (hashed, cannot be reversed)
```

**Process:**
1. User submits password during signup
2. Backend receives password via HTTPS
3. Password is hashed using bcrypt algorithm
4. Hash is stored in PostgreSQL database
5. Original password is never stored

**Verification:**
- On login, backend hashes the submitted password
- Compares with stored hash
- If match, authentication succeeds

### Database Storage

**Table:** `users`
**Column:** `hashed_password` (String, 255 chars)
**Format:** bcrypt hash string
**Example:** `$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYqBwQ5Q5Qm`

**Security:**
- Passwords are one-way encrypted
- Even database admins cannot see passwords
- Each password has unique salt
- Industry standard (bcrypt)

## Cross-Device Authentication

### How It Works

**Account Storage:**
- User account stored in backend PostgreSQL database
- Email is unique identifier
- Password hash stored securely
- Account accessible from any device

**Authentication Flow:**

1. **Device 1 - Sign Up:**
   - User creates account
   - Backend stores account in database
   - JWT token issued and stored on Device 1
   - User logged in on Device 1

2. **Device 2 - Login:**
   - User enters same email/password
   - Backend verifies credentials
   - New JWT token issued for Device 2
   - User logged in on Device 2
   - Both devices can access same account

3. **Token Management:**
   - Each device has independent JWT token
   - Tokens stored locally on each device
   - Tokens expire after 24 hours
   - Logging out on one device doesn't affect others

### Token Storage

**Mobile App:**
- Uses Flutter Secure Storage
- Encrypted storage on device
- Token stored as: `auth_token`
- Automatically sent with API requests

**Token Format:**
- JWT (JSON Web Token)
- Contains: user_id, email, expiration
- Signed with secret key
- Validated on every API request

## Login Process

### Step-by-Step

1. **User enters email/password**
2. **App sends to backend:** `POST /v1/auth/login`
3. **Backend processes:**
   - Finds user by email in database
   - Retrieves stored password hash
   - Hashes submitted password
   - Compares hashes
   - If match: creates JWT token
   - If no match: returns error
4. **Backend returns:** JWT token
5. **App stores token:** Flutter Secure Storage
6. **App fetches user info:** `GET /v1/auth/me` (with token)
7. **User logged in:** Redirected to dashboard

### Auto-Login

**On App Launch:**
1. App checks for stored token
2. If token exists:
   - Sends to backend: `GET /v1/auth/me`
   - Backend validates token
   - If valid: returns user info, user stays logged in
   - If invalid: clears token, redirects to login
3. If no token: Redirects to login

## Security Features

### Backend
- bcrypt password hashing
- JWT token authentication
- HTTPS enforcement
- SQL injection prevention
- Input validation
- Error message sanitization

### Mobile
- Encrypted token storage
- Biometric authentication option
- Secure API communication
- No password storage on device
- Automatic token refresh
- Secure logout (clears token)

## Account Data

### What's Stored in Database

**User Table:**
- id (UUID)
- email (unique, indexed)
- name
- hashed_password (bcrypt hash)
- is_active (boolean)
- created_at (timestamp)
- updated_at (timestamp)

### What's Stored on Device

**Secure Storage:**
- auth_token (JWT)
- user_id (for quick reference)
- onboarding_completed (boolean)

**NOT Stored:**
- Passwords (never stored)
- Plain text credentials
- Sensitive financial data (only transaction summaries)

## Multi-Device Support

### How Accounts Work Across Devices

1. **Centralized Storage:**
   - All account data in backend database
   - Single source of truth
   - Accessible from any device

2. **Independent Sessions:**
   - Each device has own JWT token
   - Tokens don't interfere with each other
   - Can be logged in on multiple devices simultaneously

3. **Data Sync:**
   - All devices see same transactions
   - All devices see same budgets
   - Changes on one device reflect on all devices
   - Real-time updates via API

4. **Security:**
   - Each device must authenticate separately
   - Tokens expire independently
   - Logout on one device doesn't affect others
   - Can revoke access by changing password

## Logo on Launch

### Current Implementation

**Splash Screen Shows:**
- Circular gradient icon (gold accent colors)
- Wallet icon (Icons.account_balance_wallet)
- App name: "Finance Copilot"
- Tagline: "Smart Personal Finance"

**Location:** `mobile/lib/presentation/screens/splash_screen.dart`

**Design:**
- 100x100 circular container
- Gradient from accent to accentSecondary
- Shadow effect
- Wallet icon in center
- Text below icon

**To Customize:**
- Replace wallet icon with custom logo
- Update in `app_logo.dart` widget
- Or add image asset in `assets/images/`
- Update splash screen to use image

