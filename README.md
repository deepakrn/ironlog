# IronLog

A cross-platform mobile app for personal workout planning and tracking, built with Flutter.

## Features

*   **Comprehensive Exercise Library:** Comes pre-loaded with over 500 exercises, each with a video link and smart tags.
*   **Workout Planner:** Plan your workouts for any day in the future. Define exercises, target sets, reps, and weights.
*   **Workout Execution:** Execute your planned workouts with an interactive interface that lets you log your actuals as you go.
*   **Flexible Logging:** Log unplanned workouts on the fly. Add, remove, and edit exercises and sets during your session.
*   **Detailed History:** View your completed workouts, including all sets, reps, and weights.
*   **Data Export:** Export your entire exercise library and workout history to CSV files.
*   **Customizable:** Add your own custom exercises and tags. Edit or delete any of the pre-loaded data to fit your needs.

## Getting Started

### Prerequisites

*   You will need to have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed.
*   You will need to have the Android SDK installed. The easiest way to do this is to install [Android Studio](https://developer.android.com/studio).

### Building the APK

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/deepakrn/ironlog.git
    ```

2.  **Navigate to the project directory:**
    ```bash
    cd ironlog
    ```

3.  **Get the dependencies:**
    ```bash
    flutter pub get
    ```

4.  **Build the APK:**
    ```bash
    flutter build apk --release
    ```

After the build is complete, you will find the APK file at `build/app/outputs/flutter-apk/app-release.apk`. You can then transfer this file to your Android device to install it.