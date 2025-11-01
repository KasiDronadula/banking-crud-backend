# System Architecture - Online Voting System

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                         │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Web Browser (React App)                  │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐    │  │
│  │  │  PollList  │  │ CreatePoll │  │ PollDetail │    │  │
│  │  └────────────┘  └────────────┘  └────────────┘    │  │
│  │                                                       │  │
│  │  ┌──────────────────────────────────────────────┐  │  │
│  │  │         Axios HTTP Client (API Service)       │  │  │
│  │  └──────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/REST
                            │ (JSON)
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                      APPLICATION LAYER                       │
│                    (Spring Boot Backend)                     │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              REST Controllers                         │  │
│  │  ┌────────────────┐    ┌────────────────┐          │  │
│  │  │ PollController │    │ VoteController │          │  │
│  │  │  @RestController│    │  @RestController│          │  │
│  │  └────────────────┘    └────────────────┘          │  │
│  └──────────────────────────────────────────────────────┘  │
│                            │                                 │
│                            ▼                                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Service Layer                            │  │
│  │  ┌────────────────┐    ┌────────────────┐          │  │
│  │  │  PollService   │    │  VoteService   │          │  │
│  │  │   @Service     │    │   @Service     │          │  │
│  │  └────────────────┘    └────────────────┘          │  │
│  └──────────────────────────────────────────────────────┘  │
│                            │                                 │
│                            ▼                                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Repository Layer                         │  │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────┐│  │
│  │  │PollRepository  │  │OptionRepository│  │Vote... ││  │
│  │  │ JpaRepository  │  │ JpaRepository  │  │Repo... ││  │
│  │  └────────────────┘  └────────────────┘  └────────┘│  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ JDBC
                            │ (Hibernate/JPA)
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                       DATA LAYER                             │
│                      (MySQL Database)                        │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │    polls     │  │   options    │  │    votes     │    │
│  │──────────────│  │──────────────│  │──────────────│    │
│  │ id (PK)      │  │ id (PK)      │  │ id (PK)      │    │
│  │ title        │  │ option_text  │  │ voter_email  │    │
│  │ description  │  │ vote_count   │  │ voter_name   │    │
│  │ created_date │  │ poll_id (FK) │  │ option_id(FK)│    │
│  │ end_date     │  └──────────────┘  │ poll_id (FK) │    │
│  │ status       │                     │ voted_at     │    │
│  └──────────────┘                     └──────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### Frontend Components

#### 1. PollList Component
- **Purpose**: Display all polls or active polls
- **Features**:
  - Grid layout for poll cards
  - Filter by status (All/Active)
  - Click to view details
  - Shows vote counts
- **State**: polls[], loading, filter

#### 2. CreatePoll Component
- **Purpose**: Create new polls
- **Features**:
  - Form validation
  - Dynamic option management
  - Date picker for end date
  - Success/error messages
- **State**: title, description, endDate, options[], message

#### 3. PollDetail Component
- **Purpose**: View poll details and vote
- **Features**:
  - Display poll information
  - Voting interface
  - Real-time results
  - Voter registration form
  - Duplicate vote prevention
- **State**: poll, selectedOption, voterEmail, voterName, hasVoted, message

### Backend Layers

#### 1. Controller Layer
**PollController**
- `POST /api/polls` - Create poll
- `GET /api/polls` - Get all polls
- `GET /api/polls/active` - Get active polls
- `GET /api/polls/{id}` - Get poll by ID
- `PUT /api/polls/{id}/close` - Close poll
- `DELETE /api/polls/{id}` - Delete poll

**VoteController**
- `POST /api/votes` - Cast vote
- `GET /api/votes/check` - Check if voted

#### 2. Service Layer
**PollService**
- Business logic for poll operations
- Poll creation with options
- Status management
- Result calculation

**VoteService**
- Voting business logic
- Duplicate prevention
- Vote count updates
- Validation rules

#### 3. Repository Layer
- **PollRepository**: CRUD + findByStatus
- **OptionRepository**: CRUD operations
- **VoteRepository**: CRUD + duplicate check queries

### Database Schema

#### Entity Relationships
```
Poll (1) ──────< (N) Option
  │                    │
  │                    │
  └──< (N) Vote (N) >──┘
```

#### Constraints
- **Foreign Keys**: Cascade delete
- **Unique Constraint**: (voter_email, poll_id)
- **Indexes**: poll_id, voter_email, status

## Data Flow

### Creating a Poll
```
User Input → CreatePoll Component
    ↓
Axios POST /api/polls
    ↓
PollController.createPoll()
    ↓
PollService.createPoll()
    ↓
Create Poll Entity + Option Entities
    ↓
PollRepository.save()
    ↓
Database INSERT
    ↓
Return PollDto
    ↓
Update UI
```

### Casting a Vote
```
User Selection → PollDetail Component
    ↓
Axios POST /api/votes
    ↓
VoteController.castVote()
    ↓
VoteService.castVote()
    ↓
Validate: Poll Active, Not Ended, Not Voted
    ↓
Create Vote Entity
    ↓
Update Option.voteCount
    ↓
VoteRepository.save() + OptionRepository.save()
    ↓
Database INSERT + UPDATE
    ↓
Return VoteDto
    ↓
Reload Poll with Updated Results
```

### Viewing Results
```
User Request → PollDetail Component
    ↓
Axios GET /api/polls/{id}
    ↓
PollController.getPollById()
    ↓
PollService.getPollById()
    ↓
PollRepository.findById()
    ↓
Database SELECT with JOINs
    ↓
PollMapper.mapToPollDto()
    ↓
Calculate Percentages
    ↓
Return PollDto with Results
    ↓
Render Results with Progress Bars
```

## Technology Stack Details

### Frontend Stack
```
React 18
  ├── Hooks (useState, useEffect)
  ├── Functional Components
  └── JSX

Axios
  ├── HTTP Client
  ├── Promise-based
  └── Request/Response Interceptors

CSS3
  ├── Flexbox
  ├── Grid Layout
  ├── Media Queries
  └── Animations
```

### Backend Stack
```
Spring Boot 3.4.2
  ├── Spring Web (REST)
  ├── Spring Data JPA
  ├── Spring Transaction
  └── Spring Exception Handling

Hibernate
  ├── ORM Mapping
  ├── Lazy Loading
  ├── Cascade Operations
  └── Query Generation

MySQL
  ├── InnoDB Engine
  ├── ACID Transactions
  ├── Foreign Keys
  └── Indexes
```

## Design Patterns Used

### 1. MVC Pattern
- **Model**: Entity classes (Poll, Option, Vote)
- **View**: React components
- **Controller**: REST controllers

### 2. Repository Pattern
- Abstraction over data access
- JpaRepository interface
- Custom query methods

### 3. Service Layer Pattern
- Business logic separation
- Transaction management
- Reusable operations

### 4. DTO Pattern
- Data transfer objects
- Separation of concerns
- API contract definition

### 5. Mapper Pattern
- Entity-DTO conversion
- Calculation logic
- Data transformation

## Security Architecture

### Current Implementation
```
Frontend
  ├── Input Validation
  ├── Error Handling
  └── CORS Headers

Backend
  ├── @CrossOrigin (Open)
  ├── Input Validation
  ├── Exception Handling
  └── SQL Injection Prevention (JPA)

Database
  ├── Unique Constraints
  ├── Foreign Keys
  └── Indexes
```

### Production Recommendations
```
Add Authentication Layer
  ├── JWT Tokens
  ├── OAuth2
  └── Session Management

Add Authorization
  ├── Role-Based Access
  ├── Admin/User Roles
  └── Permission Checks

Enhance Security
  ├── HTTPS Only
  ├── Rate Limiting
  ├── CSRF Protection
  ├── XSS Prevention
  └── SQL Injection (Already Protected)
```

## Scalability Considerations

### Current Capacity
- Single server deployment
- Direct database connection
- Synchronous operations
- No caching

### Scaling Options

#### Horizontal Scaling
```
Load Balancer
  ├── App Server 1
  ├── App Server 2
  └── App Server N
       ↓
  Database Cluster
  ├── Master (Write)
  └── Slaves (Read)
```

#### Caching Layer
```
Application
  ↓
Redis Cache
  ├── Poll Data
  ├── Results
  └── Session Data
  ↓
Database
```

#### Microservices (Future)
```
API Gateway
  ├── Poll Service
  ├── Vote Service
  ├── User Service
  └── Analytics Service
```

## Performance Optimization

### Database Level
- ✅ Indexes on foreign keys
- ✅ Indexes on frequently queried columns
- ✅ Lazy loading relationships
- ✅ Connection pooling (HikariCP)

### Application Level
- ✅ DTO pattern (reduce data transfer)
- ✅ Efficient queries (JPA)
- ✅ Transaction management
- ⚠️ Add caching (Redis)
- ⚠️ Add pagination

### Frontend Level
- ✅ Component-based architecture
- ✅ Conditional rendering
- ⚠️ Add lazy loading
- ⚠️ Add code splitting
- ⚠️ Optimize bundle size

## Monitoring & Logging

### Recommended Setup
```
Application Logs
  ├── Spring Boot Logging
  ├── Error Tracking
  └── Audit Logs

Performance Monitoring
  ├── Response Times
  ├── Database Queries
  └── Error Rates

Infrastructure
  ├── Server Metrics
  ├── Database Metrics
  └── Network Metrics
```

## Deployment Architecture

### Development
```
Local Machine
  ├── MySQL (localhost:3306)
  ├── Spring Boot (localhost:8080)
  └── React Dev Server (localhost:3000)
```

### Production
```
Web Server (Nginx)
  ├── Static Files (React)
  └── Reverse Proxy
       ↓
Application Server
  ├── Spring Boot JAR
  └── JVM
       ↓
Database Server
  └── MySQL
```

## API Architecture

### RESTful Design
- Resource-based URLs
- HTTP methods (GET, POST, PUT, DELETE)
- JSON request/response
- Proper status codes
- Error responses

### Request Flow
```
Client Request
  ↓
CORS Filter
  ↓
Controller
  ↓
Service (Transaction)
  ↓
Repository
  ↓
Database
  ↓
Response Mapping
  ↓
JSON Response
```

## Error Handling Flow

```
Exception Occurs
  ↓
@ControllerAdvice
  ↓
GlobalExceptionHandler
  ↓
ErrorDetails DTO
  ↓
HTTP Response (4xx/5xx)
  ↓
Frontend Error Display
```

## Conclusion

This architecture provides:
- ✅ Clear separation of concerns
- ✅ Scalable design
- ✅ Maintainable codebase
- ✅ RESTful API
- ✅ Responsive UI
- ✅ Data integrity
- ✅ Error handling

Ready for production with recommended security enhancements.
