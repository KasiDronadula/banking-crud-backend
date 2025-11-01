# Online Voting System - Deployment Guide

## Prerequisites

Before deploying the application, ensure you have the following installed:

1. **Java Development Kit (JDK) 23 or higher**
   - Download from: https://www.oracle.com/java/technologies/downloads/
   - Verify installation: `java -version`

2. **MySQL 8.0 or higher**
   - Download from: https://dev.mysql.com/downloads/mysql/
   - Verify installation: `mysql --version`

3. **Maven 3.6 or higher** (Optional - project includes Maven wrapper)
   - Download from: https://maven.apache.org/download.cgi
   - Verify installation: `mvn -version`

4. **Modern Web Browser**
   - Chrome, Firefox, Safari, or Edge (latest version)

## Step-by-Step Deployment

### Step 1: Database Setup

1. **Start MySQL Server**
   ```bash
   # On Linux/Mac
   sudo systemctl start mysql
   # or
   sudo service mysql start
   
   # On Windows
   # Start MySQL from Services or MySQL Workbench
   ```

2. **Login to MySQL**
   ```bash
   mysql -u root -p
   ```

3. **Create Database and Tables**
   ```bash
   # From project root directory
   mysql -u root -p < database-setup.sql
   ```
   
   Or manually execute the SQL commands from `database-setup.sql`

4. **Verify Database Creation**
   ```sql
   USE voting_system;
   SHOW TABLES;
   SELECT * FROM polls;
   ```

### Step 2: Configure Backend

1. **Update Database Credentials**
   
   Edit `src/main/resources/application.properties`:
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/voting_system
   spring.datasource.username=YOUR_MYSQL_USERNAME
   spring.datasource.password=YOUR_MYSQL_PASSWORD
   ```

2. **Configure Server Port (Optional)**
   
   If port 8080 is already in use, add this line:
   ```properties
   server.port=8081
   ```

### Step 3: Build Backend

1. **Navigate to Project Directory**
   ```bash
   cd /path/to/project
   ```

2. **Make Maven Wrapper Executable (Linux/Mac)**
   ```bash
   chmod +x mvnw
   ```

3. **Clean and Build**
   ```bash
   # Using Maven wrapper (recommended)
   ./mvnw clean package
   
   # Or using Maven directly
   mvn clean package
   ```

4. **Verify Build Success**
   - Look for "BUILD SUCCESS" message
   - JAR file will be created in `target/` directory

### Step 4: Run Backend

1. **Start Spring Boot Application**
   ```bash
   # Using Maven wrapper
   ./mvnw spring-boot:run
   
   # Or run the JAR directly
   java -jar target/banking-app-0.0.1-SNAPSHOT.jar
   ```

2. **Verify Backend is Running**
   - Check console output for "Started BankingAppApplication"
   - Default URL: http://localhost:8080
   - Test API: http://localhost:8080/api/polls

3. **Common Issues**
   - **Port already in use**: Change port in application.properties
   - **Database connection error**: Verify MySQL is running and credentials are correct
   - **Compilation errors**: Ensure Java 23 is installed and JAVA_HOME is set

### Step 5: Setup Frontend

1. **Navigate to Frontend Directory**
   ```bash
   cd frontend/public
   ```

2. **Option A: Open Directly in Browser**
   - Simply double-click `index.html`
   - Or right-click and select "Open with Browser"

3. **Option B: Use Local Web Server (Recommended)**
   
   **Using Python:**
   ```bash
   # Python 3
   python3 -m http.server 3000
   
   # Python 2
   python -m SimpleHTTPServer 3000
   ```
   
   **Using Node.js (http-server):**
   ```bash
   npx http-server -p 3000
   ```
   
   **Using PHP:**
   ```bash
   php -S localhost:3000
   ```

4. **Access Frontend**
   - Open browser and navigate to: http://localhost:3000
   - Or the file path if opened directly

### Step 6: Configure Frontend API URL

If your backend is running on a different port or host:

1. Edit `frontend/src/App.js`
2. Update the `API_BASE_URL` constant:
   ```javascript
   const API_BASE_URL = 'http://localhost:YOUR_PORT/api';
   ```

### Step 7: Test the Application

1. **Test Poll Creation**
   - Click "Create Poll" tab
   - Fill in poll details
   - Add at least 2 options
   - Click "Create Poll"
   - Verify success message

2. **Test Voting**
   - Go to "View Polls" tab
   - Click on a poll
   - Enter email and name
   - Select an option
   - Click "Submit Vote"
   - Verify vote is recorded

3. **Test Results**
   - View results on poll detail page
   - Verify percentages are calculated correctly
   - Check that vote counts update

4. **Test Duplicate Prevention**
   - Try voting again with same email
   - Should see error message

## Production Deployment

### Backend Deployment

1. **Build Production JAR**
   ```bash
   ./mvnw clean package -DskipTests
   ```

2. **Deploy to Server**
   - Copy JAR file to server
   - Set up as systemd service (Linux) or Windows Service
   - Configure reverse proxy (Nginx/Apache)

3. **Example systemd Service**
   ```ini
   [Unit]
   Description=Voting System Backend
   After=syslog.target
   
   [Service]
   User=votingapp
   ExecStart=/usr/bin/java -jar /opt/voting-system/app.jar
   SuccessExitStatus=143
   
   [Install]
   WantedBy=multi-user.target
   ```

### Frontend Deployment

1. **Deploy to Web Server**
   - Copy `frontend/public` directory to web server
   - Configure web server (Nginx/Apache) to serve static files

2. **Example Nginx Configuration**
   ```nginx
   server {
       listen 80;
       server_name yourdomain.com;
       
       root /var/www/voting-system;
       index index.html;
       
       location / {
           try_files $uri $uri/ /index.html;
       }
       
       location /api {
           proxy_pass http://localhost:8080;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
       }
   }
   ```

## Environment Variables

For production, use environment variables instead of hardcoded values:

```bash
export DB_URL=jdbc:mysql://localhost:3306/voting_system
export DB_USERNAME=your_username
export DB_PASSWORD=your_password
export SERVER_PORT=8080
```

Update `application.properties`:
```properties
spring.datasource.url=${DB_URL}
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}
server.port=${SERVER_PORT}
```

## Monitoring and Logs

1. **View Application Logs**
   ```bash
   # If running with Maven
   Check console output
   
   # If running as JAR
   java -jar app.jar > app.log 2>&1
   ```

2. **Enable Spring Boot Actuator** (Optional)
   
   Add to `pom.xml`:
   ```xml
   <dependency>
       <groupId>org.springframework.boot</groupId>
       <artifactId>spring-boot-starter-actuator</artifactId>
   </dependency>
   ```
   
   Access health endpoint: http://localhost:8080/actuator/health

## Troubleshooting

### Backend Issues

1. **Application won't start**
   - Check Java version: `java -version`
   - Verify JAVA_HOME is set
   - Check port availability: `netstat -an | grep 8080`

2. **Database connection errors**
   - Verify MySQL is running
   - Check credentials in application.properties
   - Test connection: `mysql -u username -p`

3. **API returns 404**
   - Verify backend is running
   - Check URL: http://localhost:8080/api/polls
   - Review application logs

### Frontend Issues

1. **CORS errors**
   - Verify @CrossOrigin annotation in controllers
   - Check browser console for specific errors
   - Ensure backend URL is correct

2. **API calls fail**
   - Check API_BASE_URL in App.js
   - Verify backend is running
   - Check browser network tab

3. **Blank page**
   - Check browser console for errors
   - Verify all script tags are loading
   - Check file paths in index.html

## Security Considerations

1. **Change default database password**
2. **Use HTTPS in production**
3. **Implement rate limiting**
4. **Add authentication/authorization**
5. **Sanitize user inputs**
6. **Use environment variables for secrets**
7. **Enable CSRF protection**
8. **Configure CORS properly**

## Performance Optimization

1. **Database Indexing**
   - Already included in schema
   - Monitor slow queries

2. **Connection Pooling**
   - Configure HikariCP settings
   - Adjust pool size based on load

3. **Caching**
   - Add Spring Cache for frequently accessed polls
   - Use Redis for distributed caching

4. **Frontend Optimization**
   - Minify JavaScript and CSS
   - Use CDN for React libraries
   - Enable browser caching

## Backup and Recovery

1. **Database Backup**
   ```bash
   mysqldump -u root -p voting_system > backup.sql
   ```

2. **Database Restore**
   ```bash
   mysql -u root -p voting_system < backup.sql
   ```

3. **Automated Backups**
   - Set up cron job for regular backups
   - Store backups in secure location

## Support

For issues or questions:
1. Check application logs
2. Review this deployment guide
3. Check README.md for API documentation
4. Verify all prerequisites are met

## Next Steps

After successful deployment:
1. Create test polls
2. Test voting functionality
3. Monitor application performance
4. Set up automated backups
5. Configure monitoring and alerts
6. Plan for scaling if needed
