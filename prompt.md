Act as a Senior iOS Developer. I need to build a "Subscription Manager App" using SwiftUI and SwiftData.

Please generate the complete project structure and core code based on the following requirements:

### 1. Data Models (Universal Architecture)
I need a "Folder-File" structure to handle both single-service and multi-channel subscriptions using a universal logic.

- **Model 1: `Platform` (The Container)**
  - `name`: String (e.g., "Twitch", "Netflix", "Bahamut")
  - `icon`: String (SF Symbol name)
  - `colorHex`: String (Hex color code)
  - `items`: [SubscriptionItem] (Relationship, deleteRule: .cascade)
  - **Computed Property**: `totalAmount` (Sum of all items' prices).

- **Model 2: `SubscriptionItem` (The Actual Subscription)**
  - `name`: String (e.g., "Standard Plan", "Streamer Shroud")
  - `price`: Double
  - `billingDay`: Int (1-31)
  - `tier`: String? (Optional)
  - `usageStatus`: Enum (Int) -> 0: Low (Waste), 1: Medium, 2: High (Value).

### 2. Smart Auto-Detection Logic (Crucial!)
Create a helper class (e.g., `PlatformStyleHelper`) to auto-detect icons and colors based on the user's input string.
Please pre-fill logic for these specific platforms:
- **YouTube/YT**: Icon "play.rectangle.fill", Color Red.
- **Twitch**: Icon "bubble.right.fill", Color Purple.
- **Netflix**: Icon "tv.fill", Color Red.
- **Disney+**: Icon "sparkles.tv.fill", Color Blue.
- **Bahamut/Anime (巴哈姆特)**: Icon "gamecontroller.fill", Color Cyan/Teal.
- **Spotify**: Icon "waveform", Color Green.
- **Default/Unknown**: Icon "creditcard.fill", Color Gray.

### 3. UI/UX Flow
**A. HomeView (Dashboard)**
- List all `Platforms`.
- Show total monthly expense sum.

**B. AddPlatformView**
- User enters a name (e.g., "Twitch").
- **Reactive UI**: As the user types, use `PlatformStyleHelper` to automatically update the Icon and Color.
- Allow manual override of Icon/Color.

**C. PlatformDetailView**
- Inside a Platform, show its list of `SubscriptionItems`.
- FAB or Navigation Bar button to "+" Add Subscription Item (Plan/Channel).

**D. AnalysisView**
- Use Swift Charts.
- BarChart showing cost per platform.
- Color the bars based on `usageStatus` (Red for Low usage, Green for High).

### 4. Technical Requirements
- Use `MVVM` pattern or logic inside Views.
- Use `Form` and `Section` for native look.
- **Important**: The app must handle unknown platforms (e.g., "My Gym") gracefully using the generic structure.
