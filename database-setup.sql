-- Create Database
CREATE DATABASE IF NOT EXISTS voting_system;
USE voting_system;

-- Create Polls Table
CREATE TABLE IF NOT EXISTS polls (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(1000),
    created_date DATETIME NOT NULL,
    end_date DATETIME,
    status VARCHAR(50) NOT NULL,
    INDEX idx_status (status)
);

-- Create Options Table
CREATE TABLE IF NOT EXISTS options (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    option_text VARCHAR(255) NOT NULL,
    vote_count INT NOT NULL DEFAULT 0,
    poll_id BIGINT NOT NULL,
    FOREIGN KEY (poll_id) REFERENCES polls(id) ON DELETE CASCADE,
    INDEX idx_poll_id (poll_id)
);

-- Create Votes Table
CREATE TABLE IF NOT EXISTS votes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voter_email VARCHAR(255) NOT NULL,
    voter_name VARCHAR(255),
    option_id BIGINT NOT NULL,
    poll_id BIGINT NOT NULL,
    voted_at DATETIME NOT NULL,
    FOREIGN KEY (option_id) REFERENCES options(id) ON DELETE CASCADE,
    FOREIGN KEY (poll_id) REFERENCES polls(id) ON DELETE CASCADE,
    UNIQUE KEY unique_voter_poll (voter_email, poll_id),
    INDEX idx_voter_email (voter_email),
    INDEX idx_poll_id (poll_id)
);

-- Insert Sample Data
INSERT INTO polls (title, description, created_date, end_date, status) VALUES
('Favorite Programming Language', 'Vote for your favorite programming language', NOW(), DATE_ADD(NOW(), INTERVAL 7 DAY), 'ACTIVE'),
('Best Web Framework', 'Which web framework do you prefer?', NOW(), DATE_ADD(NOW(), INTERVAL 5 DAY), 'ACTIVE'),
('Preferred IDE', 'What is your preferred development environment?', NOW(), NULL, 'ACTIVE');

-- Insert Options for Poll 1
INSERT INTO options (option_text, vote_count, poll_id) VALUES
('Java', 0, 1),
('Python', 0, 1),
('JavaScript', 0, 1),
('C++', 0, 1);

-- Insert Options for Poll 2
INSERT INTO options (option_text, vote_count, poll_id) VALUES
('Spring Boot', 0, 2),
('Django', 0, 2),
('Express.js', 0, 2),
('Ruby on Rails', 0, 2);

-- Insert Options for Poll 3
INSERT INTO options (option_text, vote_count, poll_id) VALUES
('IntelliJ IDEA', 0, 3),
('Visual Studio Code', 0, 3),
('Eclipse', 0, 3),
('PyCharm', 0, 3);

-- Verify Data
SELECT 'Polls Created:' as Info, COUNT(*) as Count FROM polls;
SELECT 'Options Created:' as Info, COUNT(*) as Count FROM options;
SELECT 'Votes Cast:' as Info, COUNT(*) as Count FROM votes;
