# Assets Directory

## Required Assets for Play Store

### App Icon
- **Location**: `assets/icons/app_icon.png`
- **Size**: 1024x1024 PNG
- **Format**: PNG with transparent background (optional)
- **Design**: Should represent Finance Copilot with gold accent color

### App Icon Foreground (Adaptive)
- **Location**: `assets/icons/app_icon_foreground.png`
- **Size**: 1024x1024 PNG
- **Format**: PNG with transparent background
- **Background**: Will be overlaid on adaptive background

### Splash Screen Logo
- **Location**: `assets/images/splash_logo.png`
- **Size**: Recommended 512x512 PNG
- **Background**: Transparent or matches app background (#0A0A0A)

### Feature Graphic (Play Store)
- **Size**: 1024x500 PNG
- **Design**: Showcase app features with gold accent
- **Text**: "Finance Copilot - AI Personal Finance"

### Screenshots (Play Store)
Create screenshots showing:
1. Dashboard with charts
2. Transaction list
3. Budget tracking
4. AI Insights chat
5. Analytics view
6. Upload feature

**Sizes**:
- Phone: 1080x1920 (portrait) or 1920x1080 (landscape)
- Tablet: 1200x1920 (portrait) or 1920x1200 (landscape)

## Generating Assets

### Icons
1. Create 1024x1024 design
2. Export as PNG
3. Place in `assets/icons/`
4. Run: `flutter pub run flutter_launcher_icons`

### Splash Screen
1. Create logo design
2. Export as PNG
3. Place in `assets/images/`
4. Run: `flutter pub run flutter_native_splash:create`

## Design Guidelines

### Colors
- Background: #0A0A0A (Dark)
- Accent: #F2C94C (Gold)
- Secondary: #DDA63A (Gold Secondary)
- Text: #FFFFFF (White)
- Secondary Text: #B0B0B0 (Gray)

### Typography
- Use modern, clean fonts
- Ensure readability on dark background
- Gold accents for highlights

### Style
- Modern, premium feel
- Financial/tech aesthetic
- Clean and professional
- Consistent with app theme

