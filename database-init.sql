-- CodeGeek Database Initialization Script
-- Run this if auto-migration doesn't work

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Problems table
CREATE TABLE IF NOT EXISTS problems (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL UNIQUE,
    description TEXT NOT NULL,
    difficulty VARCHAR(50),
    time_limit INTEGER DEFAULT 1000,
    memory_limit INTEGER DEFAULT 128000,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Test cases table
CREATE TABLE IF NOT EXISTS test_cases (
    id SERIAL PRIMARY KEY,
    problem_id INTEGER NOT NULL REFERENCES problems(id) ON DELETE CASCADE,
    input TEXT NOT NULL,
    expected_output TEXT NOT NULL,
    is_sample BOOLEAN DEFAULT false,
    points INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Submissions table
CREATE TABLE IF NOT EXISTS submissions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    problem_id INTEGER NOT NULL REFERENCES problems(id) ON DELETE CASCADE,
    language_id INTEGER NOT NULL,
    source_code TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    passed BOOLEAN DEFAULT false,
    total_tests INTEGER DEFAULT 0,
    passed_tests INTEGER DEFAULT 0,
    execution_time FLOAT DEFAULT 0,
    memory_used INTEGER DEFAULT 0,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User problem completion tracking
CREATE TABLE IF NOT EXISTS user_problem_completions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    problem_id INTEGER NOT NULL REFERENCES problems(id) ON DELETE CASCADE,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    first_submission_id INTEGER REFERENCES submissions(id) ON DELETE SET NULL,
    UNIQUE(user_id, problem_id)
);

-- Plagiarism reports table
CREATE TABLE IF NOT EXISTS plagiarism_reports (
    id SERIAL PRIMARY KEY,
    submission1_id INTEGER NOT NULL REFERENCES submissions(id) ON DELETE CASCADE,
    submission2_id INTEGER NOT NULL REFERENCES submissions(id) ON DELETE CASCADE,
    similarity_score FLOAT DEFAULT 0,
    analysis_result TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_problems_difficulty ON problems(difficulty);
CREATE INDEX IF NOT EXISTS idx_test_cases_problem_id ON test_cases(problem_id);
CREATE INDEX IF NOT EXISTS idx_test_cases_is_sample ON test_cases(is_sample);
CREATE INDEX IF NOT EXISTS idx_submissions_user_id ON submissions(user_id);
CREATE INDEX IF NOT EXISTS idx_submissions_problem_id ON submissions(problem_id);
CREATE INDEX IF NOT EXISTS idx_submissions_status ON submissions(status);
CREATE INDEX IF NOT EXISTS idx_user_completions_user_id ON user_problem_completions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_completions_problem_id ON user_problem_completions(problem_id);

-- Sample data (optional)
-- INSERT INTO problems (title, description, difficulty, time_limit, memory_limit)
-- VALUES 
-- ('Two Sum', 'Given an array of integers nums and an integer target, return the indices of the two numbers that add up to target.', 'easy', 1000, 128000),
-- ('Reverse String', 'Write a function that reverses a string. The input string is given as an array of characters s.', 'easy', 1000, 128000),
-- ('Valid Palindrome', 'A phrase is a palindrome if it reads the same backward and forward, after converting all uppercase letters into lowercase letters.', 'easy', 1000, 128000);

-- Insert sample test cases (if you added sample problems above)
-- INSERT INTO test_cases (problem_id, input, expected_output, is_sample, points)
-- VALUES 
-- (1, '2 7 11 15\n9', '0 1', true, 1),
-- (1, '3 2 4\n6', '1 2', true, 1),
-- (2, 'hello', 'olleh', true, 1),
-- (3, 'A man, a plan, a canal: Panama', 'true', true, 1);
