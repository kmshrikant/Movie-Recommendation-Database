USE movie_rec;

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
SET @target_user_id = 2;

WITH user_top_genres AS (
  SELECT
    ugp.genre_id,
    ugp.genre_name,
    ugp.avg_genre_rating,
    ROW_NUMBER() OVER (ORDER BY ugp.avg_genre_rating DESC, ugp.rating_events DESC) AS rn
  FROM vw_user_genre_preference ugp
  WHERE ugp.user_id = @target_user_id
),
watched_or_rated AS (
  SELECT movie_id FROM ratings WHERE user_id = @target_user_id
  UNION
  SELECT movie_id FROM watch_history WHERE user_id = @target_user_id
),
candidate_movies AS (
  SELECT DISTINCT
    m.movie_id,
    m.title,
    utg.genre_name,
    utg.avg_genre_rating AS user_genre_score
  FROM movies m
  JOIN movie_genres mg ON mg.movie_id = m.movie_id
  JOIN user_top_genres utg ON utg.genre_id = mg.genre_id
  WHERE utg.rn <= 2
    AND m.movie_id NOT IN (SELECT movie_id FROM watched_or_rated)
)
SELECT
  cm.movie_id,
  cm.title,
  cm.genre_name,
  cm.user_genre_score,
  COALESCE(vmrs.avg_rating, 0) AS global_avg_rating,
  COALESCE(vmrs.total_ratings, 0) AS total_ratings
FROM candidate_movies cm
LEFT JOIN vw_movie_rating_summary vmrs ON vmrs.movie_id = cm.movie_id
ORDER BY cm.user_genre_score DESC, global_avg_rating DESC, total_ratings DESC, cm.title;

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

-- Stored Procedures (MySQL 5.7/8 compatible)
DROP PROCEDURE IF EXISTS sp_recommend_by_genre;
DROP PROCEDURE IF EXISTS sp_recommend_by_similar_users;

DELIMITER $$

CREATE PROCEDURE sp_recommend_by_genre (
  IN p_user_id INT,
  IN p_top_genres INT
)
BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_top_genres;

  CREATE TEMPORARY TABLE tmp_top_genres AS
  SELECT
    ugp.genre_id,
    ugp.genre_name,
    ugp.avg_genre_rating
  FROM vw_user_genre_preference ugp
  WHERE ugp.user_id = p_user_id
  ORDER BY ugp.avg_genre_rating DESC, ugp.rating_events DESC
  LIMIT p_top_genres;

  SELECT DISTINCT
    m.movie_id,
    m.title,
    ttg.genre_name,
    ttg.avg_genre_rating AS user_genre_score,
    COALESCE(vmrs.avg_rating, 0) AS global_avg_rating,
    COALESCE(vmrs.total_ratings, 0) AS total_ratings
  FROM movies m
  JOIN movie_genres mg ON mg.movie_id = m.movie_id
  JOIN tmp_top_genres ttg ON ttg.genre_id = mg.genre_id
  LEFT JOIN vw_movie_rating_summary vmrs ON vmrs.movie_id = m.movie_id
  WHERE NOT EXISTS (
    SELECT 1 FROM ratings r
    WHERE r.user_id = p_user_id AND r.movie_id = m.movie_id
  )
    AND NOT EXISTS (
      SELECT 1 FROM watch_history wh
      WHERE wh.user_id = p_user_id AND wh.movie_id = m.movie_id
    )
  ORDER BY user_genre_score DESC, global_avg_rating DESC, total_ratings DESC, m.title;
END $$

CREATE PROCEDURE sp_recommend_by_similar_users (
  IN p_user_id INT,
  IN p_min_rating TINYINT
)
BEGIN
  SELECT
    m.movie_id,
    m.title,
    COUNT(DISTINCT r.user_id) AS similar_user_votes,
    ROUND(AVG(r.rating), 2) AS similar_user_movie_avg
  FROM ratings r
  JOIN (
    SELECT r2.user_id
    FROM ratings r2
    JOIN ratings t
      ON t.movie_id = r2.movie_id
     AND t.user_id = p_user_id
     AND t.rating >= p_min_rating
    WHERE r2.user_id <> p_user_id
    GROUP BY r2.user_id
  ) su ON su.user_id = r.user_id
  JOIN movies m ON m.movie_id = r.movie_id
  WHERE r.rating >= p_min_rating
    AND NOT EXISTS (
      SELECT 1
      FROM ratings rr
      WHERE rr.user_id = p_user_id
        AND rr.movie_id = r.movie_id
    )
  GROUP BY m.movie_id, m.title
  ORDER BY similar_user_votes DESC, similar_user_movie_avg DESC, m.title;
END $$

DELIMITER ;

-- Procedure calls
CALL sp_recommend_by_genre(2, 2);
CALL sp_recommend_by_similar_users(2, 4);

-- Demo shortlist queries
SELECT * FROM vw_movie_rating_summary ORDER BY avg_rating DESC, total_ratings DESC LIMIT 5;
SELECT * FROM vw_popular_movies ORDER BY total_watches DESC, avg_rating DESC LIMIT 5;
SELECT genre_name, avg_genre_rating FROM vw_user_genre_preference WHERE user_id = 2 ORDER BY avg_genre_rating DESC;