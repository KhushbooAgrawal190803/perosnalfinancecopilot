# App Flow & Features

## User Journey

### 1. First Launch
- **Splash Screen** → Logo animation (2s)
- **Onboarding** → 4 screens explaining features
- **Login/Signup** → Authentication

### 2. Main App Flow

**Dashboard (Home)**
- Monthly income/spending summary cards
- Spending trend chart (30 days)
- Category breakdown (donut chart)
- Recent transactions (last 5)
- Quick action: Upload document

**Transactions**
- List all transactions (paginated)
- Filter by category, month
- Search functionality
- Upload PDF/image button
- Tap to view full details page
- Edit category from details
- Infinite scroll loading

**Budgets**
- List all active budgets
- Progress bars with percentages
- Over/under budget indicators
- Create/edit budget
- Monthly view

**Insights**
- Monthly summary card
- Chat interface for questions
- Example: "Why did I overspend on food?"
- AI-generated recommendations

**Analytics**
- 30-day spending line chart
- Category comparison (stacked bars)
- Spending predictions
- Trend analysis

**Profile**
- User profile with avatar
- Account information
- Statistics display
- Edit profile
- Member since date

**Transaction Details**
- Full transaction information
- Category display and editing
- Date and amount details
- Transaction ID
- Edit functionality

**Settings**
- Profile navigation
- Biometric authentication toggle
- Currency selection
- Data export
- App version
- Privacy policy
- Logout

## Core Features

### Authentication
- Email/password signup
- Login with JWT tokens
- Secure token storage
- Auto-login on app open

### Transaction Management
- Upload PDF bank statements
- Upload receipt images (OCR)
- Manual entry
- Auto-categorization
- Edit categories
- Filter & search

### Budget Tracking
- Set category budgets
- Monthly tracking
- Visual progress indicators
- Over-budget alerts

### AI Features
- Transaction categorization
- Monthly insights
- Natural language queries
- Spending predictions

### Data Visualization
- Donut charts (category breakdown)
- Line charts (spending trends)
- Stacked bar charts (comparisons)
- Progress indicators

## API Endpoints Used

**Auth:**
- POST /v1/auth/signup
- POST /v1/auth/login
- GET /v1/auth/me

**Transactions:**
- GET /v1/transactions
- POST /v1/transactions/import
- PATCH /v1/transactions/{id}/category

**Upload:**
- POST /v1/upload/pdf
- POST /v1/upload/image

**AI:**
- POST /v1/ai/query
- POST /v1/ai/insights

**Budgets:**
- GET /v1/budgets
- POST /v1/budgets
- GET /v1/budgets/progress

## Data Flow

1. **Upload** → PDF/image → OCR → Extract text
2. **Import** → Parse transactions → Categorize → Store
3. **Display** → Fetch from API → Show in UI
4. **AI Query** → Vector search → LLM → Response
5. **Budget** → Calculate spending → Compare to limit → Show progress

