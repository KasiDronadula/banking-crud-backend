# Online Voting System

A full-stack online voting system built with React (frontend) and Spring Boot (backend).

## Features

- **Create Polls**: Create polls with multiple options and optional end dates
- **Vote**: Cast votes on active polls (one vote per email per poll)
- **View Results**: Real-time voting results with percentages and visual progress bars
- **Poll Management**: View all polls, filter by status, and close polls
- **Duplicate Prevention**: Prevents users from voting multiple times using email tracking

## Technology Stack

### Backend
- Java 23
- Spring Boot 3.4.2
- Spring Data JPA (Hibernate)
- MySQL Database
- Maven

### Frontend
- React 18
- HTML5
- CSS3
- JavaScript (ES6+)
- Axios for API calls

## Database Schema

### Tables
- **polls**: Stores poll information (id, title, description, created_date, end_date, status)
- **options**: Stores poll options (id, option_text, vote_count, poll_id)
- **votes**: Tracks individual votes (id, voter_email, voter_name, option_id, poll_id, voted_at)

## Setup Instructions

### Prerequisites
- Java 23 or higher
- MySQL 8.0 or higher
- Maven 3.6 or higher
- Modern web browser

### Backend Setup

1. **Create MySQL Database**
   ```sql
   CREATE DATABASE voting_system;
   ```

2. **Configure Database Connection**
   Update `src/main/resources/application.properties` with your MySQL credentials:
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/voting_system
   spring.datasource.username=your_username
   spring.datasource.password=your_password
   ```

3. **Build the Application**
   ```bash
   ./mvnw clean package
   ```

4. **Run the Application**
   ```bash
   ./mvnw spring-boot:run
   ```
   
   The backend will start on `http://localhost:8080`

### Frontend Setup

1. **Open the Frontend**
   Simply open `frontend/public/index.html` in a web browser, or serve it using a local web server:
   
   ```bash
   cd frontend/public
   python3 -m http.server 3000
   ```
   
   Then navigate to `http://localhost:3000`

## API Endpoints

### Poll Endpoints
- `POST /api/polls` - Create a new poll
- `GET /api/polls` - Get all polls
- `GET /api/polls/active` - Get active polls only
- `GET /api/polls/{id}` - Get poll by ID
- `PUT /api/polls/{id}/close` - Close a poll
- `DELETE /api/polls/{id}` - Delete a poll

### Vote Endpoints
- `POST /api/votes` - Cast a vote
- `GET /api/votes/check?pollId={pollId}&voterEmail={email}` - Check if user has voted

## Usage

### Creating a Poll
1. Click on "Create Poll" tab
2. Enter poll title and description
3. Add at least 2 options
4. Optionally set an end date
5. Click "Create Poll"

### Voting
1. Browse available polls in "View Polls" tab
2. Click on a poll to view details
3. Enter your email and name
4. Select an option
5. Click "Submit Vote"

### Viewing Results
- Results are displayed in real-time with percentages
- Visual progress bars show vote distribution
- Total vote count is displayed

## Project Structure

```
/vercel/sandbox/
├── src/
│   ├── main/
│   │   ├── java/net/javaguides/banking/
│   │   │   ├── entity/          # JPA entities
│   │   │   ├── dto/             # Data Transfer Objects
│   │   │   ├── repository/      # JPA repositories
│   │   │   ├── service/         # Business logic
│   │   │   ├── controller/      # REST controllers
│   │   │   ├── Mapper/          # Entity-DTO mappers
│   │   │   └── exception/       # Exception handling
│   │   └── resources/
│   │       └── application.properties
│   └── test/
├── frontend/
│   ├── public/
│   │   ├── index.html          # Main HTML file
│   │   └── styles.css          # Styling
│   └── src/
│       └── App.js              # React application
├── pom.xml
└── README.md
```

## Security Features

- Email-based vote tracking prevents duplicate voting
- Unique constraint on voter_email + poll_id in database
- CORS enabled for frontend-backend communication
- Input validation on both frontend and backend

## Future Enhancements

- User authentication and authorization
- Admin dashboard for poll management
- Real-time updates using WebSockets
- Export results to PDF/CSV
- Poll categories and tags
- Anonymous voting option
- Vote editing within time window
- Email notifications

## License

This project is open source and available for educational purposes.
