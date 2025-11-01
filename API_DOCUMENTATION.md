# Online Voting System - API Documentation

## Base URL
```
http://localhost:8080/api
```

## Response Format
All responses are in JSON format.

## Error Handling
Errors return appropriate HTTP status codes with error details:

```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "Error message",
  "details": "uri=/api/polls/999",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

## API Endpoints

### Poll Management

#### 1. Create Poll
Creates a new poll with multiple options.

**Endpoint:** `POST /api/polls`

**Request Body:**
```json
{
  "title": "Favorite Programming Language",
  "description": "Vote for your favorite programming language",
  "endDate": "2025-11-08T23:59:59",
  "options": [
    "Java",
    "Python",
    "JavaScript",
    "C++"
  ]
}
```

**Response:** `201 Created`
```json
{
  "id": 1,
  "title": "Favorite Programming Language",
  "description": "Vote for your favorite programming language",
  "createdDate": "2025-11-01T10:00:00",
  "endDate": "2025-11-08T23:59:59",
  "status": "ACTIVE",
  "options": [
    {
      "id": 1,
      "optionText": "Java",
      "voteCount": 0,
      "percentage": 0.0
    },
    {
      "id": 2,
      "optionText": "Python",
      "voteCount": 0,
      "percentage": 0.0
    },
    {
      "id": 3,
      "optionText": "JavaScript",
      "voteCount": 0,
      "percentage": 0.0
    },
    {
      "id": 4,
      "optionText": "C++",
      "voteCount": 0,
      "percentage": 0.0
    }
  ],
  "totalVotes": 0
}
```

**cURL Example:**
```bash
curl -X POST http://localhost:8080/api/polls \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Favorite Programming Language",
    "description": "Vote for your favorite programming language",
    "endDate": "2025-11-08T23:59:59",
    "options": ["Java", "Python", "JavaScript", "C++"]
  }'
```

---

#### 2. Get All Polls
Retrieves all polls regardless of status.

**Endpoint:** `GET /api/polls`

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "title": "Favorite Programming Language",
    "description": "Vote for your favorite programming language",
    "createdDate": "2025-11-01T10:00:00",
    "endDate": "2025-11-08T23:59:59",
    "status": "ACTIVE",
    "options": [...],
    "totalVotes": 5
  },
  {
    "id": 2,
    "title": "Best Web Framework",
    "description": "Which web framework do you prefer?",
    "createdDate": "2025-11-01T11:00:00",
    "endDate": null,
    "status": "CLOSED",
    "options": [...],
    "totalVotes": 10
  }
]
```

**cURL Example:**
```bash
curl http://localhost:8080/api/polls
```

---

#### 3. Get Active Polls
Retrieves only active polls.

**Endpoint:** `GET /api/polls/active`

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "title": "Favorite Programming Language",
    "description": "Vote for your favorite programming language",
    "createdDate": "2025-11-01T10:00:00",
    "endDate": "2025-11-08T23:59:59",
    "status": "ACTIVE",
    "options": [...],
    "totalVotes": 5
  }
]
```

**cURL Example:**
```bash
curl http://localhost:8080/api/polls/active
```

---

#### 4. Get Poll by ID
Retrieves a specific poll with all details and current results.

**Endpoint:** `GET /api/polls/{id}`

**Path Parameters:**
- `id` (Long) - Poll ID

**Response:** `200 OK`
```json
{
  "id": 1,
  "title": "Favorite Programming Language",
  "description": "Vote for your favorite programming language",
  "createdDate": "2025-11-01T10:00:00",
  "endDate": "2025-11-08T23:59:59",
  "status": "ACTIVE",
  "options": [
    {
      "id": 1,
      "optionText": "Java",
      "voteCount": 3,
      "percentage": 60.0
    },
    {
      "id": 2,
      "optionText": "Python",
      "voteCount": 2,
      "percentage": 40.0
    }
  ],
  "totalVotes": 5
}
```

**Error Response:** `404 Not Found`
```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "Poll does not exist",
  "details": "uri=/api/polls/999",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

**cURL Example:**
```bash
curl http://localhost:8080/api/polls/1
```

---

#### 5. Close Poll
Closes an active poll, preventing further votes.

**Endpoint:** `PUT /api/polls/{id}/close`

**Path Parameters:**
- `id` (Long) - Poll ID

**Response:** `200 OK`
```json
{
  "id": 1,
  "title": "Favorite Programming Language",
  "description": "Vote for your favorite programming language",
  "createdDate": "2025-11-01T10:00:00",
  "endDate": "2025-11-08T23:59:59",
  "status": "CLOSED",
  "options": [...],
  "totalVotes": 5
}
```

**cURL Example:**
```bash
curl -X PUT http://localhost:8080/api/polls/1/close
```

---

#### 6. Delete Poll
Permanently deletes a poll and all associated data.

**Endpoint:** `DELETE /api/polls/{id}`

**Path Parameters:**
- `id` (Long) - Poll ID

**Response:** `200 OK`
```json
"Poll deleted successfully"
```

**cURL Example:**
```bash
curl -X DELETE http://localhost:8080/api/polls/1
```

---

### Voting Operations

#### 7. Cast Vote
Casts a vote for a specific option in a poll.

**Endpoint:** `POST /api/votes`

**Request Body:**
```json
{
  "pollId": 1,
  "optionId": 2,
  "voterEmail": "john.doe@example.com",
  "voterName": "John Doe"
}
```

**Response:** `201 Created`
```json
{
  "id": 1,
  "voterEmail": "john.doe@example.com",
  "voterName": "John Doe",
  "optionId": 2,
  "pollId": 1,
  "votedAt": "2025-11-01T10:30:00"
}
```

**Error Responses:**

**Poll Not Found:** `404 Not Found`
```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "Poll does not exist",
  "details": "uri=/api/votes",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

**Poll Not Active:** `404 Not Found`
```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "Poll is not active",
  "details": "uri=/api/votes",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

**Already Voted:** `404 Not Found`
```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "You have already voted in this poll",
  "details": "uri=/api/votes",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

**Poll Ended:** `404 Not Found`
```json
{
  "timestamp": "2025-11-01T10:30:00",
  "message": "Poll has ended",
  "details": "uri=/api/votes",
  "errorCode": "ACCOUNT_NOT_FOUND"
}
```

**cURL Example:**
```bash
curl -X POST http://localhost:8080/api/votes \
  -H "Content-Type: application/json" \
  -d '{
    "pollId": 1,
    "optionId": 2,
    "voterEmail": "john.doe@example.com",
    "voterName": "John Doe"
  }'
```

---

#### 8. Check If Voted
Checks if a user has already voted in a specific poll.

**Endpoint:** `GET /api/votes/check`

**Query Parameters:**
- `pollId` (Long) - Poll ID
- `voterEmail` (String) - Voter's email address

**Response:** `200 OK`
```json
{
  "hasVoted": true
}
```

**cURL Example:**
```bash
curl "http://localhost:8080/api/votes/check?pollId=1&voterEmail=john.doe@example.com"
```

---

## Data Models

### Poll
```json
{
  "id": "Long",
  "title": "String",
  "description": "String",
  "createdDate": "LocalDateTime (ISO 8601)",
  "endDate": "LocalDateTime (ISO 8601) | null",
  "status": "String (ACTIVE | CLOSED)",
  "options": "Array<Option>",
  "totalVotes": "Integer"
}
```

### Option
```json
{
  "id": "Long",
  "optionText": "String",
  "voteCount": "Integer",
  "percentage": "Double (0.0 - 100.0)"
}
```

### Vote
```json
{
  "id": "Long",
  "voterEmail": "String",
  "voterName": "String",
  "optionId": "Long",
  "pollId": "Long",
  "votedAt": "LocalDateTime (ISO 8601)"
}
```

### CreatePollRequest
```json
{
  "title": "String (required)",
  "description": "String (optional)",
  "endDate": "LocalDateTime (ISO 8601, optional)",
  "options": "Array<String> (required, min 2)"
}
```

### CastVoteRequest
```json
{
  "pollId": "Long (required)",
  "optionId": "Long (required)",
  "voterEmail": "String (required)",
  "voterName": "String (required)"
}
```

---

## Status Codes

| Code | Description |
|------|-------------|
| 200  | OK - Request successful |
| 201  | Created - Resource created successfully |
| 404  | Not Found - Resource not found or business rule violation |
| 500  | Internal Server Error - Unexpected error |

---

## Business Rules

1. **Poll Creation**
   - Title is required
   - At least 2 options required
   - End date is optional
   - New polls are created with ACTIVE status

2. **Voting**
   - Poll must be ACTIVE
   - Poll must not have ended (if end date is set)
   - One vote per email per poll
   - Voter email and name are required

3. **Results**
   - Percentages are calculated in real-time
   - Percentages are rounded to 2 decimal places
   - Total votes are sum of all option vote counts

4. **Poll Status**
   - ACTIVE: Poll is open for voting
   - CLOSED: Poll is closed, no more votes accepted

---

## Testing with Postman

### Import Collection

Create a Postman collection with the following requests:

1. **Create Poll**
   - Method: POST
   - URL: `{{baseUrl}}/polls`
   - Body: Raw JSON (see Create Poll example)

2. **Get All Polls**
   - Method: GET
   - URL: `{{baseUrl}}/polls`

3. **Get Active Polls**
   - Method: GET
   - URL: `{{baseUrl}}/polls/active`

4. **Get Poll by ID**
   - Method: GET
   - URL: `{{baseUrl}}/polls/{{pollId}}`

5. **Cast Vote**
   - Method: POST
   - URL: `{{baseUrl}}/votes`
   - Body: Raw JSON (see Cast Vote example)

6. **Check If Voted**
   - Method: GET
   - URL: `{{baseUrl}}/votes/check?pollId={{pollId}}&voterEmail={{email}}`

7. **Close Poll**
   - Method: PUT
   - URL: `{{baseUrl}}/polls/{{pollId}}/close`

8. **Delete Poll**
   - Method: DELETE
   - URL: `{{baseUrl}}/polls/{{pollId}}`

### Environment Variables
```
baseUrl: http://localhost:8080/api
pollId: 1
email: test@example.com
```

---

## Rate Limiting (Future Enhancement)

Consider implementing rate limiting to prevent abuse:
- Max 10 poll creations per hour per IP
- Max 100 votes per hour per IP
- Max 1000 API calls per hour per IP

---

## CORS Configuration

The API is configured to accept requests from any origin (`*`). In production, restrict this to specific domains:

```java
@CrossOrigin(origins = "https://yourdomain.com")
```

---

## Authentication (Future Enhancement)

Current implementation uses email-based identification. Consider adding:
- JWT authentication
- OAuth2 integration
- API keys for programmatic access
- Role-based access control (Admin, User)

---

## Pagination (Future Enhancement)

For large datasets, implement pagination:

```
GET /api/polls?page=0&size=10&sort=createdDate,desc
```

---

## Filtering (Future Enhancement)

Add filtering capabilities:

```
GET /api/polls?status=ACTIVE&createdAfter=2025-11-01
```

---

## Webhooks (Future Enhancement)

Notify external systems of events:
- Poll created
- Vote cast
- Poll closed
- Voting threshold reached
