# Servora

<p align="center">
  <img src="assets/branding/app_icon.png" alt="Servora app icon" width="120">
</p>

<h3 align="center">Trusted services, simplified.</h3>

<p align="center">Discover local professionals, compare quotations and manage everyday services — all in one place.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android">
</p>

## About Servora

Servora is a mobile service marketplace that connects customers with local service professionals. Customers can discover providers, request services, compare quotations and track jobs, while providers can manage their work, showcase completed projects and earn performance-based rewards.

### Service categories

Plumbing · Electrical · Painting · Carpentry · Masonry · Gardening · Cleaning · Mechanics

## Features

| For customers | For service providers |
| --- | --- |
| Discover and compare local professionals | Create and manage a professional profile |
| Create requests with budgets, photos and locations | Discover relevant service requests |
| Receive and compare quotations | Submit and manage quotations |
| Explore personalized provider recommendations | Manage assigned jobs and availability |
| Track job progress and service history | Showcase completed work in a portfolio |
| Review completed services | Track rewards, ranks and estimated earnings |
| Manage personal account and preferences | Manage service categories and rates |

Additional features include role-specific dashboards, light and dark themes, account recovery, GPS-assisted location entry, in-app activity notifications and phone or WhatsApp contact options.

## How it works

```mermaid
flowchart LR
    A[Request a service] --> B[Compare quotations]
    B --> C[Select a provider]
    C --> D[Track the job]
    D --> E[Review completed work]
    E --> F[Rewards and portfolio]
```

## Intelligent recommendations

Servora ranks providers using an explainable weighted scoring system that considers budget fit, estimated quality, customer feedback, reliability, completion time, proximity, experience and provider rank.

Customers can adjust their priorities to find providers that better match their needs. The recommendation engine uses weighted rules and similarity-based rating estimates rather than a trained machine-learning model. The final selection always remains with the customer.

## Provider rewards

Providers earn points for completed and reviewed jobs, positive ratings, timely completion and quick quotation responses.

| Rank | Points | Service charge |
| --- | ---: | ---: |
| Bronze | 0–49 | 10% |
| Silver | 50–119 | 8% |
| Gold | 120+ | 5% |

Earnings and service charges are recorded estimates; Servora does not currently process payments or transfer money.

## Technology stack

| Component | Technology |
| --- | --- |
| Mobile application | Flutter, Dart, Material Design |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Data access | Firestore transactions and security rules |
| Location | Geolocator |
| Media | Image Picker |
| External communication | URL Launcher |
| Local preferences | Shared Preferences |

## Architecture

```mermaid
flowchart TD
    UI[Flutter UI] --> F[Feature modules]
    F --> R[Command repository]
    F --> S[Recommendation and reward services]
    R --> A[Firebase Authentication]
    R --> DB[Cloud Firestore]
    DB --> SEC[Security rules]
    F --> DEV[Location, media and communication]
    F --> P[Local preferences]
```

### Project structure

```text
servora/
├── android/             # Native Android configuration
├── assets/branding/      # App icon and splash branding
├── lib/
│   ├── app/             # Application shell, themes and branding
│   ├── core/            # Shared widgets and utilities
│   ├── features/        # Application feature modules
│   ├── models/          # Data models
│   ├── repositories/    # Data access and commands
│   ├── services/        # Recommendation and reward logic
│   ├── strategies/      # Recommendation strategies
│   ├── firebase_options.dart
│   └── main.dart
├── test/                # Test suite
├── firebase.json
├── firestore.rules
└── pubspec.yaml
```

## Getting started

Install Flutter, Git, the Android SDK and a compatible JDK (Java 17). Connect an Android device or start an emulator.

```bash
git clone -b development https://github.com/Dhanika24/servora.git
cd servora
flutter pub get
flutter run
```

For a separate Firebase project, enable Email/Password authentication and Cloud Firestore, configure the app with FlutterFire, and review the repository's Firestore security rules before deployment. Keep private credentials out of version control.

## Privacy and security

Servora is designed around authenticated access, role and ownership checks, validated job transitions, restricted access to private contact and location details, and consent-based sharing of completed-work photos.

## Future enhancements

- Integrated online payments
- Remote push notifications
- Scalable media storage
- Enhanced recommendation capabilities

## Contributing

Feedback, bug reports and improvements are welcome through the [GitHub issue tracker](https://github.com/Dhanika24/servora/issues).

---

<p align="center"><strong>Servora — Trusted services, simplified.</strong></p>
