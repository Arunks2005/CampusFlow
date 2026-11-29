# CampusFlow – Lift Monitoring System

## Project Overview
CampusFlow is a lift monitoring system designed for CHRIST University Central Block. The application aims to provide information about lift locations, movement directions and floor-wise waiting queues. It helps students and staff understand lift availability and waiting conditions across different floors.

## Objectives
- Display the current floor of each lift.
- Identify lift movement as Up, Down or Idle.
- Monitor the number of people waiting outside lifts on each floor.
- Display separate waiting counts for people going Up and Down.
- Provide a centralized dashboard for lift monitoring.
- Explore edge computing for faster, local data processing.

## Main Features
1. **Dashboard Overview:** Displays a summary of lift information and queue conditions.
2. **Lift Location Tracking:** Shows the current floor, movement direction and last updated time of lifts.
3. **Floor Queue Monitoring:** Displays the number of people waiting outside lifts on each floor, separated into Up and Down queues.
4. **Lift Status:** Shows whether a lift is moving Up, moving Down or Idle.

## Technologies Used
- Flutter
- Dart
- Git
- GitHub
- Raspberry Pi (proposed edge computing hardware)
- Camera and sensors (proposed for people counting and lift tracking)

## Team Contributions

| Team Member | Module | Responsibilities |
|---|---|---|
| Member 1 | Dashboard Overview | Dashboard layout, summary and navigation |
| Member 2 | Floor Queue Monitoring | Floor-wise waiting counts and Up/Down queues |
| Member 3 | Lift Location Tracking | Current floor, lift direction and status updates |

## Project Structure

```text
CampusFlow/
│
├── lib/
│   └── main.dart
│
├── assets/
├── test/
├── android/
├── windows/
├── web/
├── pubspec.yaml
└── README.md
```

## Installation and Execution

### Prerequisites
- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio
- Git

### Steps to Run

1. Clone the repository:

```bash
git clone https://github.com/Arunks2005/CampusFlow.git
```

2. Navigate to the project folder:

```bash
cd CampusFlow
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Git and GitHub Workflow

The project uses Git and GitHub for collaborative development and version control.

- A separate feature branch is maintained for each team member.
- Changes are committed with meaningful commit messages.
- Feature branches are pushed to GitHub.
- Pull Requests are used to review and integrate changes.
- Merge conflicts are identified and resolved before integration.

### Branches

- `main` – Main project branch.
- `feature/CAMP-1-dashboard-overview` – Dashboard overview.
- `feature/Camp-3-floor-queues` – Floor queue monitoring.
- `feature/Camp-5-lift-status` – Lift location and status tracking.

### Merge Conflict Demonstration

A merge conflict was demonstrated by modifying the same dashboard subtitle in `lib/main.dart` across multiple feature branches.

Original line:

```dart
'Lift movement and lobby queues',
```

Different changes made by team members:

- Member 1: `CampusFlow Dashboard Overview`
- Member 2: `Floor-wise Lift Queue Monitoring`
- Member 3: `Live Lift Location and Status`

Git identified the conflicting changes during merging. The conflict was resolved by selecting the final heading:

```dart
'CampusFlow Lift Monitoring System',
```

The resolved file was staged and committed to complete the merge.

## Future Enhancements
- Integrate real-time lift floor detection using sensors.
- Implement camera-based people counting.
- Use Raspberry Pi for edge-based processing.
- Connect the application to a backend database.
- Display real-time lift and queue updates.

## Repository
GitHub: https://github.com/Arunks2005/CampusFlow

---

**CampusFlow – Making Campus Lift Monitoring Smarter.**
