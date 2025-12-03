# Authentication Summary

## Password Storage

**How passwords are stored:**
- Passwords are NEVER stored in plain text
- Backend uses bcrypt hashing (industry standard)
- Each password gets unique salt automatically
- Hash is one-way (cannot be reversed to get original password)
- Stored in PostgreSQL database as hash string

**Example:**
- User password: "mypassword123"
- Stored in DB: "$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYqBwQ5Q5Qm"
- Even database admins cannot see original password

## Account Creation & Login

### Sign Up Process
1. User enters: email, name, password
2. App sends to backend via HTTPS
3. Backend hashes password with bcrypt
4. Backend stores in database (email, name, hashed_password)
5. Backend creates JWT token
6. App stores token securely
7. User is logged in

### Login Process
1. User enters: email, password
2. App sends to backend
3. Backend finds user by email
4. Backend hashes submitted password
5. Backend compares with stored hash
6. If match: creates JWT token, returns to app
7. If no match: returns error
8. App stores token, user logged in

## Cross-Device Access

### How It Works

**Account is stored in backend database:**
- One account per email
- Accessible from any device
- Same email/password works everywhere

**Each device gets its own token:**
- Device 1: Has token A
- Device 2: Has token B
- Both tokens access same account
- Tokens are independent
- Logging out on one device doesn't affect the other

**Data sync:**
- All devices see same transactions
- All devices see same budgets
- Changes on one device appear on all devices
- Real-time via API calls

### Example Flow

**User on Phone:**
1. Signs up → Account created in backend
2. Gets token → Stored on phone
3. Adds transaction → Saved to backend
4. Logs out → Token cleared on phone

**User on Tablet (later):**
1. Opens app → No token found
2. Logs in with same email/password
3. Gets new token → Stored on tablet
4. Sees same transactions (from backend)
5. Can add/edit transactions
6. Changes sync to backend

**Both devices:**
- Can be logged in simultaneously
- See same data
- Independent tokens
- No conflicts

## Token System

**JWT Token Contains:**
- User ID
- Email
- Expiration time (24 hours)
- Signature (verified by backend)

**Token Storage:**
- Mobile: Flutter Secure Storage (encrypted)
- Sent automatically with every API request
- Validated by backend on each request
- Expires after 24 hours (user must login again)

**Security:**
- Tokens are signed with secret key
- Cannot be forged
- Backend validates on every request
- Expired tokens are rejected

## Logo on Launch

**Current Logo:**
- Circular gradient icon (gold colors)
- Wallet icon (Material Icons)
- App name: "Finance Copilot"
- Tagline: "Smart Personal Finance"

**Location:**
- Widget: `mobile/lib/presentation/widgets/app_logo.dart`
- Used in: Splash screen, onboarding

**To Change Logo:**
1. Add image to `mobile/assets/images/logo.png`
2. Update `app_logo.dart` to use image instead of icon
3. Or replace wallet icon with different Material icon

## Security Measures

**Backend:**
- bcrypt password hashing
- JWT token authentication
- HTTPS required
- SQL injection prevention
- Input validation

**Mobile:**
- Encrypted token storage
- No password storage
- Secure API communication
- Biometric option
- Automatic token validation

## Files

**Backend Security:**
- `backend/app/core/security.py` - Password hashing, JWT
- `backend/app/services/auth_service.py` - Authentication logic
- `backend/app/models/user.py` - User database model

**Mobile Security:**
- `mobile/lib/data/local/storage_service.dart` - Secure storage
- `mobile/lib/application/providers/auth_provider.dart` - Auth state
- `mobile/lib/presentation/widgets/app_logo.dart` - Logo widget

