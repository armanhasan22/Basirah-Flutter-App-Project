-- ==========================================
-- Database Schema for Basirah Islamic App
-- Dialect: PostgreSQL
-- Covers: Login, Sign Up, Tracker, Tasbih, Profile
-- ==========================================

-- 1. Authentication & User Profile
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,              -- Changed AUTO_INCREMENT to SERIAL
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    division VARCHAR(50) DEFAULT 'Dhaka',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL
);

-- 2. User Settings
CREATE TABLE user_settings (
    setting_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    notifications_enabled BOOLEAN DEFAULT TRUE,
    language_code VARCHAR(10) DEFAULT 'en',
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 3. Namaj Tracker
CREATE TABLE prayer_tracker (
    tracker_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    date DATE NOT NULL,
    -- Using varchar with check constraint instead of inline ENUM for better portability
    prayer_name VARCHAR(20) NOT NULL CHECK (prayer_name IN ('Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha')),
    status SMALLINT NOT NULL DEFAULT 0,      -- Changed TINYINT to SMALLINT. 0: None, 1: Done, 2: Missed
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Removed 'ON UPDATE' (requires trigger in Postgres)
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE (user_id, date, prayer_name)
);

-- 4. Tasbih History
CREATE TABLE tasbih_logs (
    log_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    zikr_name VARCHAR(255) NOT NULL,
    count INT NOT NULL,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 5. Qibla & Location Data
CREATE TABLE location_cache (
    cache_id SERIAL PRIMARY KEY,
    division_name VARCHAR(50) UNIQUE NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    timezone VARCHAR(50) DEFAULT 'Asia/Dhaka'
);
