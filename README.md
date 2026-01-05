# SweatMates - Fitness Accountability App

A SwiftUI iOS app for couples and groups to maintain workout streaks together with weekly wagers for accountability.

## Features

- **Workout Photo Logging**: Take and save photos of your workouts as proof
- **Streak Tracking**: Maintain daily workout streaks with your partner or group
- **Weekly Leaderboards**: See who's crushing it each week
- **Wager System**: Set stakes for those who fall behind (dinner, money, romantic favors, etc.)
- **Photo Gallery**: Browse all workout photos with filters by member
- **Gen Z Aesthetic**: Modern, vibrant UI with gradients and emojis

## Requirements

- Mac computer with Xcode 15.0 or later
- iOS 17.0 or later for deployment
- Apple Developer account (free for testing, $99/year for App Store)

## Getting Started

### 1. Open the Project

1. Navigate to the `SweatMates` folder
2. Double-click `SweatMates.xcodeproj` to open in Xcode

### 2. Configure Signing

1. In Xcode, select the project in the navigator (left sidebar)
2. Select the "SweatMates" target
3. Go to "Signing & Capabilities" tab
4. Select your Team from the dropdown (you may need to add your Apple ID)
5. Xcode will automatically create a bundle identifier

### 3. Run the App

1. Select a simulator from the device menu (e.g., "iPhone 15 Pro")
2. Click the Play button (▶️) or press `Cmd + R`
3. The app will build and launch in the simulator

## App Flow

### First Launch (Onboarding)

1. **Welcome Screen**: Introduction to the app
2. **Create Profile**: Choose your emoji and enter your name
3. **Add Members**: Add your partner or group members
4. **Setup Group**:
   - Name your group
   - Choose week reset day (Sunday or Monday)
   - Select wager type (dinner, money, romantic favor, etc.)

### Home Screen

- View current streaks for all members
- Weekly leaderboard showing workout counts
- Current wager display
- Buttons to log workouts and view gallery

### Logging Workouts

1. Tap "log workout" button
2. Choose a photo from your library
3. Optionally add a caption
4. Save to maintain your streak

### Gallery

- View all workout photos
- Filter by member
- See workout timestamps

### Settings

- View group info
- See member stats
- Reset data if needed

## Tech Stack

- **SwiftUI**: Modern declarative UI framework
- **UserDefaults**: Data persistence
- **FileManager**: Photo storage
- **PhotosUI**: Photo picker integration

## Project Structure

```
SweatMates/
├── Models/
│   ├── User.swift          # User data model
│   ├── Group.swift         # Group configuration
│   ├── Wager.swift         # Wager types
│   ├── Workout.swift       # Workout entry
│   └── WeeklyStats.swift   # Weekly tracking
├── Services/
│   ├── DataManager.swift   # Data persistence
│   └── PhotoManager.swift  # Photo storage
├── Views/
│   ├── Onboarding/         # First-time setup
│   ├── Home/               # Main screen
│   ├── Camera/             # Photo capture
│   ├── Gallery/            # Photo browser
│   └── Settings/           # App settings
└── SweatMatesApp.swift     # App entry point
```

## How Streaks Work

- Log a workout each day to maintain your streak
- If you skip a day, your streak resets to 0
- Multiple workouts on the same day don't increase streak
- Consecutive days increment your streak counter

## Weekly Wager System

- Week resets on your chosen day (Sunday or Monday)
- Member with fewest workouts "loses" the week
- Loser must complete the wager (pay up, buy dinner, etc.)
- Leaderboard resets each week

## Customization Ideas

Want to modify the app? Here are some ideas:

- Add push notifications for workout reminders
- Integrate with HealthKit for automatic workout detection
- Add social sharing features
- Create workout challenges and badges
- Add group chat functionality
- Implement CloudKit for multi-device sync

## Publishing to App Store

1. Join Apple Developer Program ($99/year)
2. Set up App Store Connect
3. Create app listing with screenshots and description
4. Archive your app in Xcode
5. Submit for review

## Troubleshooting

**Can't select photos**: Make sure photo library permissions are granted in iOS Settings

**App crashes on launch**: Check Xcode console for error messages

**Build errors**: Clean build folder (Shift + Cmd + K) and rebuild

## Support

Built with Claude Code. For questions about the code structure or modifications, refer to the comments in each file.

---

Built for couples and squads who keep each other accountable 💪🔥
