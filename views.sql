USE movie_rec;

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