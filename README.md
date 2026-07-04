# LifeOS

A premium, offline-first personal routine tracker and dashboard application built using Flutter. **LifeOS** is designed with rich, modern aesthetics (glassmorphism, transparent system bars, and dynamic micro-animations) to help you manage your daily habits, task streaks, and financial logs smoothly.

---

## 🚀 Key Features

### 1. Unified Dashboard
* **At-a-Glance Metrics**: View your task completion rates, budget consumption, and streak milestones in a central hub.
* **Premium Cards**: Implements custom UI designs with gradients, elevation details, and clean layouts.

### 2. Task & Routine Management
* **Structured Life Areas**: Automatically tracks tasks across 9 pre-defined life areas:
  * 💼 Work
  * 💙 Flutter Development
  * 🎓 BCA Studies
  * 📟 Embedded Systems
  * 🏋️ Workout
  * 🍳 Cooking
  * 🧺 Laundry
  * 📹 Content Creation
  * 📚 Reading
* **Smart Local Notifications**: Native scheduled reminders matching the user's localized time zone via `flutter_timezone`.
* **Micro-Animations**:
  * Satisfying pop-scale animations on toggling checkboxes.
  * Sleek top-sliding glassmorphic banner overlay to notify users of task completion or resets.
  * Celebratory confetti animation triggered on reaching streak milestones.

### 3. Expense Management
* **Fast Logging**: Quick-entry forms for adding daily expenses.
* **Categorization & Budgets**: Keep track of where funds go and view progress bars of your limits.
* **History Logs**: Interactive views of historical transactions.

### 4. Streak Tracking & Profile
* **Consistency Engine**: Track active streaks specifically in high-value categories (such as Flutter, Workout, and Cooking).
* **System Settings**: Choose between Light, Dark, or System theme preferences.

---

## 🛠️ Technology Stack

* **Framework**: [Flutter](https://flutter.dev) (Dart)
* **Local Persistence**: [Hive](https://pub.dev/packages/hive) (highly efficient local NoSQL database)
* **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc) (BLoC pattern separating business logic from UI)
* **Notifications**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) with `timezone`
* **Local Timezone Retrieval**: [flutter_timezone](https://pub.dev/packages/flutter_timezone)

---

## 📁 Repository Structure

```text
lib/
├── core/
│   ├── constants/       # Global colors, typography, spacing, and LifeStructure definitions
│   ├── database/        # Hive initialization and database services
│   ├── extensions/      # BuildContext and theme helper extensions
│   ├── services/        # Timezone & Local notification services
│   └── widgets/         # Shared UI cards, inputs, and empty states
└── features/
    ├── dashboard/       # Dashboard screens and visual progress summaries
    ├── expenses/        # Budgeting, transaction lists, and financial analytics
    ├── profile/         # Settings, theme switches, and streak metrics
    └── tasks/           # Calendar view, tasks list, state handling, and animation overlays
```

---

## ⚙️ Getting Started

### Prerequisites
Make sure you have the Flutter SDK installed on your system. Run `flutter doctor` to verify your setup.

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/me_v1.git
   cd me_v1
   ```

2. Fetch pub dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app in development mode:
   ```bash
   flutter run
   ```

4. Build a production release build:
   ```bash
   # Android APK
   flutter build apk --release

   # iOS IPA
   flutter build ipa --release
   ```
