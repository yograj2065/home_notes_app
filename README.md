Home Manager Pro
Home Manager Pro is a robust Flutter application designed to help users organize various aspects of home management, including groceries, chores, appointments, and general kitchen notes. It utilizes shared_preferences for local data persistence, allowing data to persist across app sessions.
witching between different categories of tasks.
Features
 Task Management: Add, view, complete, and delete tasks within specific categories.
Categories: Predefined categories for Groceries, Chores, Appointments, and Kitchen Notes, each with a distinct color scheme.
Priority Levels: Assign High, Medium, or Low priority to tasks.
Data Persistence: Tasks and user preferences (dark mode status) are saved locally using shared_preferences.
Search Functionality: Easily filter tasks within a category by title or note content.
Dark Mode Support: Toggle between light and dark themes.
Real-time Clock Display: A persistent display of the current date and time in the app bar.
Responsive Design: Uses NavigationRail and Expanded widgets suitable for different screen sizes.
Technical Stack
Framework: Flutter (Dart)
Local Storage: The shared_preferences package is used for saving data locally.
Serialization: dart:convert is used for encoding/decoding Task objects to/from JSON strings for storage.
Getting Started
Prerequisites
Flutter SDK installed on your system.
Installation
Clone the repository:
bash
git clone github.com
cd home-manager-pro
Use code with caution.

Install dependencies:
The required packages (flutter/material.dart, shared_preferences, dart:convert, dart:async) are managed via the pubspec.yaml file. Simply run the following command in the project directory to fetch them:
bash
flutter pub get
Use code with caution.

Run the app:
bash
flutter run
Use code with caution.

Code Overview
The application is structured around a few key components:
HomeManagerPro (Stateful Widget): The main container for the application, handling theme state, navigation, search query, and the core task data logic.
Task (Class): A model class defining the structure of a task (title, note, priority, completed status) and providing toJson/fromJson methods for persistence.
TaskBoard (Stateful Widget): Manages the display and interaction logic for the tasks within a specific category, including the add task modal (_showAddTaskModal).
_initPrefs(): Asynchronously loads saved tasks and dark mode settings when the app starts.
_saveTasks(): Saves the current state of tasks in a specific category to local storage.
How to Use
Use the Navigation Rail on the left to switch between categories (Groceries, Chores, etc.).
Tap the + floating action button to add a new task, specifying a title, optional note, and priority.
Use the checkbox next to a task to mark it as completed (tasks sort automatically to the bottom when completed).
Tap the trash icon to permanently delete a task.
Use the search bar in the App Bar to filter the visible tasks.
Tap the moon/sun icon in the App Bar to toggle dark mode.
