# TechMatch – Academic Collaboration Platform

**Find your team. Connect with mentors. Build better projects.**

TechMatch is a mobile application designed to help students discover teammates, form project teams, and connect with mentors based on their skills and interests.
Built as a Semester 4 Mini Project at **SIES Graduate School of Technology**, TechMatch brings peer matching, team management, mentorship, and collaboration into one platform.

## ✨ Features

### 👥 Skill-Based Peer Matching
- Discover students based on their technical domains.
- Explore profiles through a swipe-based interface.
- Filter students by AI/ML, Web Development, and Data Science.
- Connect with peers through mutual matching.

### 🤝 Team Management
- Create and manage project teams.
- Invite students to join your team.
- Assign team leadership and manage members.
- View team details and collaborate in one place.

### 🎓 Mentorship System
- Discover mentors based on their expertise.
- Send structured mentorship requests with project details.
- Request guidance for skill development, idea validation, or guided projects.
- Manage mentorship interactions through dedicated features.

### 💬 Collaboration & Progress Tracking
- Team group chat for communication.
- Mentorship session tracking.
- Shared Goal Board with deadlines and milestones.
- Track project goals and completion progress.

### 🔐 Secure Authentication
- Role-based access for Participants, Mentors, and Admins.
- JWT-based authentication.
- Password hashing using bcryptjs.
- Dedicated interfaces based on user roles.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter & Dart | Cross-platform mobile application |
| Node.js & Express.js | Backend API and business logic |
| MongoDB Atlas | Cloud database |
| JWT | Authentication and session management |
| bcryptjs | Password hashing |
| REST API | Frontend-backend communication |
| Git & GitHub | Version control and collaboration |

## 🏗️ System Architecture

TechMatch follows a three-tier architecture:

1. **Client Layer:** Flutter mobile application
2. **Application Layer:** Node.js and Express.js REST API
3. **Data Layer:** MongoDB Atlas database

The mobile application communicates with the backend through REST APIs. Authentication middleware protects API routes and supports role-based access.

## 📱 Application Screens

The application includes:

- Role selection and authentication
- Student profile and peer discovery
- Find a Team and Find a Mentor
- Team creation and management
- Mentorship requests
- Chats and team communication
- Mentor dashboard and Goal Board
- Admin dashboard

## 🚀 Getting Started

### Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/Akshu121796/techmatch.git
   ```

2. Navigate to the project:

   ```bash
   cd techmatch
   ```

3. Install Flutter dependencies:

   ```bash
   flutter pub get
   ```

4. Configure the backend environment variables and database connection according to the server configuration.

5. Start the backend server.

6. Run the Flutter application:

   ```bash
   flutter run
   ```

## 🧪 Testing

TechMatch was tested on a **Samsung Galaxy A23 running Android 14**.

Testing included:
- Authentication and profile management
- Peer discovery and matching
- Team creation and member invitations
- Mentorship request workflows
- Group messaging
- Admin functionality
- Integration between the Flutter app, backend, and database

According to the project report, **20 out of 20 test cases passed**.

## 👩‍💻 Project Team

- **Anoushka Rajesh**
- **Akshata Chettiar**
- **Pavitra Boga**
- **Aarthi Chettiar**


## 🔮 Future Improvements

- AI-based skill matching and recommendations
- Real-time chat using WebSockets
- Push notifications
- Wider deployment and user feedback

## Built for Mini project - SEM 4

## If you find TechMatch interesting, consider giving the repository a star!⭐

Thank you for checking out TechMatch!
