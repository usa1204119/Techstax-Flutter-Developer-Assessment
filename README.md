# Mini TaskHub

Mini TaskHub is a Flutter app with Supabase authentication and task CRUD functionality, featuring a clean dashboard UI, proper async handling, and a scalable code structure.

## Features

✅ **Authentication**
- Email & password Sign Up
- Email & password Login
- Logout
- Redirect unauthenticated users to Login screen
- Redirect authenticated users to Dashboard
- Input validation and error handling

🏠 **Dashboard**
- Display tasks for the logged-in user
- Fetch tasks from Supabase database
- Show task list with task title and pending status
- Loading state
- Empty state when no tasks exist

➕ **Task Management**
- Add new task with simple title input
- Bottom sheet UI for adding tasks
- Store task in Supabase
- Delete task with delete icon per task
- Mark task as completed (bonus feature)
- task editing



🎨 **UI & UX**
- Dark theme inspired by Figma
- Custom colors and typography
- Responsive layout
- Subtle animations (fade / slide)
- Toggle light/dark theme
- Real-time updates using Supabase Realtime

## Project Setup

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Dart SDK
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd mini_taskhub
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Supabase Configuration**
   - Create a new Supabase project
   - Create a `tasks` table with the following schema:
     ```sql
     CREATE TABLE tasks (
       id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
       title TEXT NOT NULL,
       is_completed BOOLEAN DEFAULT FALSE,
       user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
       created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
     );
     
     -- Enable RLS (Row Level Security)
     ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
     
     -- Create policy for users to see their own tasks
     CREATE POLICY "Users can view their own tasks" ON tasks
       FOR SELECT USING (auth.uid() = user_id);
     
     -- Create policy for users to insert their own tasks
     CREATE POLICY "Users can insert their own tasks" ON tasks
       FOR INSERT WITH CHECK (auth.uid() = user_id);
     
     -- Create policy for users to update their own tasks
     CREATE POLICY "Users can update their own tasks" ON tasks
       FOR UPDATE USING (auth.uid() = user_id);
     
     -- Create policy for users to delete their own tasks
     CREATE POLICY "Users can delete their own tasks" ON tasks
       FOR DELETE USING (auth.uid() = user_id);
     ```

4. **Update Supabase Configuration**
   - Replace the Supabase URL and anon key in `lib/main.dart` with your project credentials:
   ```dart
   await Supabase.initialize(
     url: 'YOUR_SUPABASE_URL',
     anonKey: 'YOUR_SUPABASE_ANON_KEY',
   );
   ```

### Running the App

1. **Run in debug mode**
   ```bash
   flutter run
   ```

2. **Hot Reload vs Hot Restart**
   - **Hot Reload** (press `r` in terminal): Reloads UI changes while preserving app state
   - **Hot Restart** (press `R` in terminal): Restarts the app, clearing all state
   - Use Hot Reload for UI changes, Hot Restart for state or logic changes

## Testing

Run the unit tests:
```bash
flutter test
```

The project includes unit tests for the Task model's `fromJson`/`toJson` methods.

## Demo Video

The demo video showcases:
- Login flow with validation
- Adding new tasks
- Deleting tasks
- Marking tasks as completed
- Logout functionality

## Architecture

```
lib/
├── app/
│   └── theme.dart              # App theme and colors
├── auth/
│   ├── auth_service.dart       # Authentication logic
│   ├── login_screen.dart       # Login UI
│   └── signup_screen.dart      # Sign up UI
├── dashboard/
│   ├── dashboard_screen.dart   # Main dashboard
│   ├── task_model.dart         # Task data model
│   └── task_tile.dart          # Reusable task widget
├── services/
│   └── supabase_service.dart   # Supabase operations
└── main.dart                   # App entry point
```

## Technologies Used

- **Flutter**: Cross-platform mobile development
- **Supabase**: Backend-as-a-Service (Authentication & Database)
- **Dart**: Programming language

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.
