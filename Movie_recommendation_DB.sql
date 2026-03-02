CREATE DATABASE movie_rec;
USE movie_rec;
-- =========================
-- Movie Recommendation DB (MySQL)
-- =========================

DROP TABLE IF EXISTS wishlist;
DROP TABLE IF EXISTS watch_history;
DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS movie_cast;
DROP TABLE IF EXISTS people;
DROP TABLE IF EXISTS movie_genres;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  age INT NULL,
  city VARCHAR(80) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE movies (
  movie_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  release_year INT NULL,
  runtime_min INT NULL,
  language VARCHAR(40) NULL,
  maturity_rating VARCHAR(10) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE genres (
  genre_id INT AUTO_INCREMENT PRIMARY KEY,
  genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movie_genres (
  movie_id INT NOT NULL,
  genre_id INT NOT NULL,
  PRIMARY KEY (movie_id, genre_id),
  CONSTRAINT fk_mg_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
  CONSTRAINT fk_mg_genre FOREIGN KEY (genre_id) REFERENCES genres(genre_id) ON DELETE CASCADE
);

CREATE TABLE people (
  person_id INT AUTO_INCREMENT PRIMARY KEY,
  person_name VARCHAR(120) NOT NULL
);

CREATE TABLE movie_cast (
  movie_id INT NOT NULL,
  person_id INT NOT NULL,
  role ENUM('actor','director') NOT NULL,
  character_name VARCHAR(120) NULL,
  PRIMARY KEY (movie_id, person_id, role),
  CONSTRAINT fk_mc_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
  CONSTRAINT fk_mc_person FOREIGN KEY (person_id) REFERENCES people(person_id) ON DELETE CASCADE
);

CREATE TABLE ratings (
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  rated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, movie_id),
  CONSTRAINT fk_r_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_r_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE
);

CREATE TABLE watch_history (
  watch_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  watched_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  watch_minutes INT NOT NULL DEFAULT 0,
  completed_flag TINYINT(1) NOT NULL DEFAULT 0,
  CONSTRAINT fk_wh_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_wh_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE
);

CREATE TABLE wishlist (
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, movie_id),
  CONSTRAINT fk_w_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_w_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE
);

-- Helpful Indexes (performance)
CREATE INDEX idx_ratings_movie ON ratings(movie_id);
CREATE INDEX idx_ratings_user ON ratings(user_id);
CREATE INDEX idx_wh_user_time ON watch_history(user_id, watched_at);
CREATE INDEX idx_mg_genre ON movie_genres(genre_id);

SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM movies;
SELECT COUNT(*) FROM ratings;

USE movie_rec;

-- Users
INSERT INTO users (name, age, city) VALUES
('Aarav', 24, 'Delhi'),
('Siya', 28, 'Mumbai'),
('Kabir', 31, 'Bengaluru'),
('Meera', 26, 'Pune'),
('Rohan', 29, 'Hyderabad');

-- Movies
INSERT INTO movies (title, release_year, runtime_min, language, maturity_rating) VALUES
('Inception', 2010, 148, 'English', 'PG-13'),
('Interstellar', 2014, 169, 'English', 'PG-13'),
('3 Idiots', 2009, 170, 'Hindi', 'PG-13'),
('Dangal', 2016, 161, 'Hindi', 'PG-13'),
('The Dark Knight', 2008, 152, 'English', 'PG-13'),
('Zindagi Na Milegi Dobara', 2011, 155, 'Hindi', 'PG-13');

-- Genres
INSERT INTO genres (genre_name) VALUES
('Action'),
('Drama'),
('Sci-Fi'),
('Comedy'),
('Adventure');

-- Movie-Genre mapping
INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1, 1), (1, 3), (1, 5),
(2, 2), (2, 3), (2, 5),
(3, 2), (3, 4),
(4, 2), (4, 5),
(5, 1), (5, 2),
(6, 2), (6, 4), (6, 5);

-- People (actors/directors)
INSERT INTO people (person_name) VALUES
('Christopher Nolan'),
('Leonardo DiCaprio'),
('Matthew McConaughey'),
('Aamir Khan'),
('Nitesh Tiwari'),
('Christian Bale'),
('Hrithik Roshan'),
('Zoya Akhtar');

-- Movie cast / directors
INSERT INTO movie_cast (movie_id, person_id, role, character_name) VALUES
(1, 1, 'director', NULL),
(1, 2, 'actor', 'Cobb'),
(2, 1, 'director', NULL),
(2, 3, 'actor', 'Cooper'),
(3, 4, 'actor', 'Rancho'),
(4, 5, 'director', NULL),
(4, 4, 'actor', 'Mahavir Singh Phogat'),
(5, 1, 'director', NULL),
(5, 6, 'actor', 'Bruce Wayne'),
(6, 8, 'director', NULL),
(6, 7, 'actor', 'Arjun');

-- Ratings
INSERT INTO ratings (user_id, movie_id, rating) VALUES
(1, 1, 5),
(1, 2, 5),
(1, 3, 4),
(2, 2, 5),
(2, 5, 4),
(3, 3, 5),
(3, 4, 4),
(4, 6, 5),
(4, 3, 4),
(5, 1, 4),
(5, 5, 5);

-- Watch history
INSERT INTO watch_history (user_id, movie_id, watch_minutes, completed_flag) VALUES
(1, 1, 148, 1),
(1, 2, 169, 1),
(2, 2, 169, 1),
(2, 5, 152, 1),
(3, 3, 170, 1),
(3, 4, 150, 0),
(4, 6, 155, 1),
(5, 5, 152, 1);

-- Wishlist
INSERT INTO wishlist (user_id, movie_id) VALUES
(1, 5),
(2, 1),
(3, 2),
(4, 4),
(5, 6);
SELECT COUNT(*) AS users_count FROM users;
SELECT COUNT(*) AS movies_count FROM movies;



DROP VIEW IF EXISTS vw_movie_rating_summary;
DROP VIEW IF EXISTS vw_user_genre_preference;
DROP VIEW IF EXISTS vw_popular_movies;

-- Per movie rating stats
CREATE VIEW vw_movie_rating_summary AS
SELECT
  m.movie_id,
  m.title,
  m.release_year,
  m.language,
  COUNT(r.user_id) AS total_ratings,
  ROUND(AVG(r.rating), 2) AS avg_rating
FROM movies m
LEFT JOIN ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title, m.release_year, m.language;

-- User genre affinity from explicit ratings
CREATE VIEW vw_user_genre_preference AS
SELECT
  r.user_id,
  mg.genre_id,
  g.genre_name,
  COUNT(*) AS rating_events,
  ROUND(AVG(r.rating), 2) AS avg_genre_rating
FROM ratings r
JOIN movie_genres mg ON mg.movie_id = r.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
GROUP BY r.user_id, mg.genre_id, g.genre_name;

-- Popularity from watch history + ratings
CREATE VIEW vw_popular_movies AS
SELECT
  m.movie_id,
  m.title,
  COUNT(DISTINCT wh.watch_id) AS total_watches,
  SUM(CASE WHEN wh.completed_flag = 1 THEN 1 ELSE 0 END) AS completed_watches,
  ROUND(AVG(r.rating), 2) AS avg_rating
FROM movies m
LEFT JOIN watch_history wh ON wh.movie_id = m.movie_id
LEFT JOIN ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title;

-- 1) Top rated movies (at least 2 ratings)
SELECT
  movie_id,
  title,
  avg_rating,
  total_ratings
FROM vw_movie_rating_summary
WHERE total_ratings >= 2
ORDER BY avg_rating DESC, total_ratings DESC, title;

-- 2) Most popular by watch count
SELECT
  movie_id,
  title,
  total_watches,
  completed_watches,
  avg_rating
FROM vw_popular_movies
ORDER BY total_watches DESC, completed_watches DESC, avg_rating DESC;

-- 3) Genre-wise best movies
SELECT
  g.genre_name,
  m.title,
  ROUND(AVG(r.rating), 2) AS avg_rating,
  COUNT(r.user_id) AS rating_count
FROM movies m
JOIN movie_genres mg ON mg.movie_id = m.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
LEFT JOIN ratings r ON r.movie_id = m.movie_id
GROUP BY g.genre_name, m.movie_id, m.title
HAVING COUNT(r.user_id) > 0
ORDER BY g.genre_name, avg_rating DESC, rating_count DESC;

-- 4) User-specific recommendations by favorite genres
-- Change user id here:
SET @target_user_id = 1;

-- 5) Similar users (simple overlap score) and their liked movies
SET @target_user_id = 2;

WITH target_movies AS (
  SELECT movie_id
  FROM ratings
  WHERE user_id = @target_user_id AND rating >= 4
),
similar_users AS (
  SELECT
    r.user_id,
    COUNT(*) AS overlap_count,
    ROUND(AVG(r.rating), 2) AS similar_user_avg
  FROM ratings r
  JOIN target_movies tm ON tm.movie_id = r.movie_id
  WHERE r.user_id <> @target_user_id
  GROUP BY r.user_id
),
recommend_from_similar AS (
  SELECT
    r.movie_id,
    COUNT(DISTINCT r.user_id) AS similar_user_votes,
    ROUND(AVG(r.rating), 2) AS similar_user_movie_avg
  FROM ratings r
  JOIN similar_users su ON su.user_id = r.user_id
  WHERE r.rating >= 4
    AND r.movie_id NOT IN (
      SELECT movie_id FROM ratings WHERE user_id = @target_user_id
    )
  GROUP BY r.movie_id
)
SELECT
  m.movie_id,
  m.title,
  rfs.similar_user_votes,
  rfs.similar_user_movie_avg
FROM recommend_from_similar rfs
JOIN movies m ON m.movie_id = rfs.movie_id
ORDER BY rfs.similar_user_votes DESC, rfs.similar_user_movie_avg DESC, m.title;

USE movie_rec;
SELECT VERSION();

SHOW PROCEDURE STATUS
WHERE Db = 'movie_rec'
  AND Name IN ('sp_recommend_by_genre','sp_recommend_by_similar_users');
  
  USE movie_rec;
USE movie_rec;
CALL sp_recommend_by_genre(2, 2);
CALL sp_recommend_by_similar_users(2, 4);
