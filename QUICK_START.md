# Quick Start Guide - Online Voting System

Get your voting system up and running in 5 minutes!

## Prerequisites Check

Before starting, verify you have:
- ✅ Java 23+ installed (`java -version`)
- ✅ MySQL 8.0+ installed and running
- ✅ Maven (optional, project includes wrapper)

## 5-Minute Setup

### Step 1: Database Setup (2 minutes)

```bash
# Login to MySQL
mysql -u root -p

# Run the setup script
source database-setup.sql

# Or manually:
CREATE DATABASE voting_system;
exit;
```

### Step 2: Configure Backend (1 minute)

Edit `src/main/resources/application.properties`:

```properties
spring.datasource.username=YOUR_USERNAME
spring.datasource.password=YOUR_PASSWORD
```

### Step 3: Start Backend (1 minute)

```bash
# Make wrapper executable (Linux/Mac only)
chmod +x mvnw

# Start the application
./mvnw spring-boot:run
```

Wait for: `Started BankingAppApplication in X seconds`

### Step 4: Open Frontend (1 minute)

**Option A - Direct:**
```bash
# Open in browser
open frontend/public/index.html
# or double-click the file
```

**Option B - Web Server:**
```bash
cd frontend/public
python3 -m http.server 3000
# Then open: http://localhost:3000
```

## Verify Installation

### Test Backend
```bash
curl http://localhost:8080/api/polls
```

Should return JSON array of polls.

### Test Frontend
1. Open frontend in browser
2. Click "Create Poll" tab
3. Create a test poll
4. Vote on the poll
5. View results

## Quick Test

Run the automated test script:
```bash
./test-api.sh
```

## Common Issues

### "Port 8080 already in use"
Add to `application.properties`:
```properties
server.port=8081
```
Update frontend `API_BASE_URL` to match.

### "Access denied for user"
Check MySQL credentials in `application.properties`

### "CORS error"
Verify backend is running on port 8080 (or update frontend URL)

### "Blank page"
Check browser console for errors. Ensure all scripts are loading.

## What's Next?

1. **Create Your First Poll**
   - Go to "Create Poll" tab
   - Add title, description, and options
   - Click "Create Poll"

2. **Cast Votes**
   - Browse polls in "View Polls"
   - Click on a poll
   - Enter email and name
   - Select option and vote

3. **View Results**
   - Results update in real-time
   - See percentages and vote counts
   - Visual progress bars

## Sample Data

The database setup script includes 3 sample polls:
1. Favorite Programming Language
2. Best Web Framework
3. Preferred IDE

## API Testing

Use the provided test script:
```bash
./test-api.sh
```

Or test manually with curl:
```bash
# Get all polls
curl http://localhost:8080/api/polls

# Create a poll
curl -X POST http://localhost:8080/api/polls \
  -H "Content-Type: application/json" \
  -d '{
    "title": "My Poll",
    "description": "Test poll",
    "options": ["Option 1", "Option 2"]
  }'

# Cast a vote
curl -X POST http://localhost:8080/api/votes \
  -H "Content-Type: application/json" \
  -d '{
    "pollId": 1,
    "optionId": 1,
    "voterEmail": "test@example.com",
    "voterName": "Test User"
  }'
```

## Project Structure

```
/vercel/sandbox/
├── src/main/java/          # Backend Java code
├── src/main/resources/     # Configuration files
├── frontend/               # React frontend
│   ├── public/            # HTML, CSS, JS
│   └── src/               # React components
├── database-setup.sql     # Database schema
├── test-api.sh           # API test script
├── README.md             # Full documentation
├── DEPLOYMENT_GUIDE.md   # Deployment instructions
└── API_DOCUMENTATION.md  # API reference
```

## Features Overview

✅ Create polls with multiple options
✅ Vote on active polls
✅ Real-time results with percentages
✅ Duplicate vote prevention
✅ Poll management (create, view, close)
✅ Responsive design
✅ RESTful API
✅ MySQL database with JPA/Hibernate

## Need Help?

1. Check `README.md` for detailed documentation
2. See `DEPLOYMENT_GUIDE.md` for troubleshooting
3. Review `API_DOCUMENTATION.md` for API details
4. Check application logs for errors

## Production Deployment

For production deployment:
1. See `DEPLOYMENT_GUIDE.md`
2. Configure environment variables
3. Set up HTTPS
4. Configure proper CORS
5. Enable security features
6. Set up automated backups

## Development Tips

### Hot Reload Backend
```bash
./mvnw spring-boot:run -Dspring-boot.run.jvmArguments="-Dspring.devtools.restart.enabled=true"
```

### View Database
```bash
mysql -u root -p voting_system
SELECT * FROM polls;
SELECT * FROM options;
SELECT * FROM votes;
```

### Clear All Votes
```sql
USE voting_system;
DELETE FROM votes;
UPDATE options SET vote_count = 0;
```

### Reset Database
```bash
mysql -u root -p voting_system < database-setup.sql
```

## Performance Tips

- Database is indexed for optimal performance
- Connection pooling is configured automatically
- Frontend uses CDN for React libraries
- API responses include calculated percentages

## Security Notes

⚠️ **Development Mode**
- CORS is open to all origins
- No authentication required
- Database credentials in plain text

🔒 **For Production**
- Restrict CORS to specific domains
- Add authentication/authorization
- Use environment variables for secrets
- Enable HTTPS
- Implement rate limiting

## Next Steps

1. ✅ Complete quick start
2. 📖 Read full documentation
3. 🧪 Run test suite
4. 🎨 Customize frontend styling
5. 🔐 Add authentication (optional)
6. 🚀 Deploy to production

## Support

For issues or questions:
- Check logs: Console output or `logs/` directory
- Review documentation files
- Test API endpoints with curl
- Verify database connection

---

**Congratulations!** 🎉 Your voting system is ready to use!

Start creating polls and collecting votes!
