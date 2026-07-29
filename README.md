# 🚀 SkillPath — AI-Powered Learning Roadmap App

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Provider-6366F1?style=for-the-badge&logoColor=white" />
</p>

**SkillPath** is a Flutter mobile application that generates personalized learning roadmaps based on your career goals, skill level, and available time. Track your progress with structured topics, subtopics, quizzes, streaks, and detailed analytics — all backed by Firebase.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🎯 **AI Roadmap Generator** | Get a customized learning path based on your goal (Web Dev, Data Science, Mobile, DSA, etc.), experience level, daily time, and preferences |
| 🔐 **Firebase Authentication** | Secure email/password signup, login, password reset, and account management via Firebase Auth |
| ☁️ **Cloud Sync** | All roadmap data, progress, and streaks stored in Cloud Firestore — accessible across devices |
| 📊 **Progress Tracking** | Visual progress bars, completion percentages, and topic status tracking (Todo → In Progress → Done) |
| 🔥 **Streak System** | Daily learning streak counter with automatic reset logic and activity tracking |
| ⏱️ **Time Invested** | Tracks total hours invested across all learning activities |
| 📝 **Interactive Quizzes** | Built-in quizzes for each topic with score tracking and pass/fail feedback |
| 📈 **Analytics Dashboard** | Custom-painted line charts and bar charts for progress visualization |
| 🗂️ **Multi-Roadmap** | Create, switch between, and manage multiple roadmaps simultaneously |
| 🎨 **Premium UI** | Material 3 design with gradient cards, custom animations, and glassmorphism effects |

---

## 📱 Screenshots

> _Coming soon_

---

## 🏗️ Architecture

```
lib/
├── main.dart                          # App entry point, Firebase init, Provider setup
├── models/
│   ├── roadmap.dart                   # Roadmap, Section, Topic, Subtopic, Quiz models
│   └── user.dart                      # AppUser model with Firebase User factory
├── providers/
│   ├── auth_provider.dart             # Authentication state management (ChangeNotifier)
│   └── roadmap_provider.dart          # Roadmap & progress state management
├── services/
│   ├── ai_generator.dart              # Roadmap generation engine (keyword-based templates)
│   ├── auth_service.dart              # Firebase Auth wrapper
│   └── storage_service.dart           # Cloud Firestore data persistence
├── views/
│   ├── auth/
│   │   ├── login_screen.dart          # Login page with form validation
│   │   └── signup_screen.dart         # Registration with password strength meter
│   ├── dashboard/
│   │   ├── dashboard_shell.dart       # Bottom navigation shell
│   │   ├── tab_home.dart              # Home dashboard with progress, streak, current topic
│   │   ├── tab_roadmap.dart           # Full roadmap view with expandable sections
│   │   ├── tab_tasks.dart             # Action items / task list
│   │   ├── tab_progress.dart          # Analytics with custom charts
│   │   └── tab_profile.dart           # Profile, account settings, roadmap management
│   ├── setup/
│   │   ├── setup_flow.dart            # Multi-step onboarding wizard (PageView)
│   │   ├── step_goal.dart             # Goal selection step
│   │   ├── step_level.dart            # Experience level step
│   │   ├── step_time.dart             # Daily time commitment step
│   │   ├── step_preferences.dart      # Learning preferences step
│   │   └── generating_screen.dart     # Roadmap generation loading animation
│   ├── topics/
│   │   ├── topic_details.dart         # Topic detail view with subtopic checklist
│   │   └── quiz_view.dart             # Interactive quiz with answer feedback
│   └── welcome_screen.dart            # Onboarding / landing page
└── widgets/
    ├── custom_charts.dart             # CustomPainter line chart & bar chart
    └── premium_card.dart              # Reusable PremiumCard, GlassCard, GradientButton
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter (Dart) |
| **State Management** | Provider (`ChangeNotifier`, `Consumer`, `MultiProvider`) |
| **Authentication** | Firebase Auth (email/password) |
| **Database** | Cloud Firestore |
| **UI Design** | Material 3, Custom Painting, Animations |
| **Charts** | Custom `CustomPainter` implementations (no external chart libs) |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.12.1)
- [Firebase CLI](https://firebase.google.com/docs/cli) installed
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/) installed
- A Firebase project at [console.firebase.google.com](https://console.firebase.google.com)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/roadmap_ai.git
   cd roadmap_ai
   ```

2. **Configure Firebase**
   ```bash
   # Install FlutterFire CLI if not installed
   dart pub global activate flutterfire_cli

   # Configure Firebase (select your project and platforms)
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` and platform-specific config files.

3. **Enable Firebase services** in the [Firebase Console](https://console.firebase.google.com):
   - **Authentication** → Enable "Email/Password" sign-in provider
   - **Cloud Firestore** → Create a database (start in test mode or configure security rules)

4. **Install dependencies**
   ```bash
   flutter pub get
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

### Firestore Security Rules (Recommended)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## 📂 Firestore Data Structure

```
users/{uid}/
├── (profile fields)
│   ├── activeRoadmapId: string
│   ├── streakCount: number
│   ├── timeInvested: number
│   ├── lastActiveDate: string
│   └── username: string
└── roadmaps/{roadmapId}/
    ├── id: string
    ├── title: string
    ├── level: string
    ├── dailyTime: string
    ├── preferences: string[]
    ├── progress: number (0.0 – 1.0)
    ├── createdAt: string (ISO 8601)
    └── sections: [
          {
            id, title, isExpanded,
            topics: [
              {
                id, title, description, estimatedHours, status,
                subtopics: [ { id, title, isCompleted } ],
                quiz: {
                  isCompleted, score,
                  questions: [ { question, options, correctIndex, selectedIndex } ]
                }
              }
            ]
          }
        ]
```

---

## 🧪 Available Roadmap Paths

The AI generator currently supports template-based roadmaps for:

- 🌐 **Full Stack Web Development** — HTML, CSS, JS, React, Node.js, databases, deployment
- 📊 **Data Science** — Python, statistics, ML, data visualization, deep learning
- 📱 **Mobile Development** — Flutter/native, UI design, state management, APIs
- 💻 **Competitive Programming / DSA** — Arrays, trees, graphs, DP, algorithms
- 🔧 **Custom Goals** — Generic roadmap builder for any topic

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Email/password authentication |
| `cloud_firestore` | Cloud database |
| `shared_preferences` | Local caching |
| `cupertino_icons` | iOS-style icons |

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  Made with ❤️ using Flutter & Firebase
</p>
