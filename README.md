# Movie Recommendation Project (MySQL)

This project builds a movie recommendation database and runs basic recommendation logic in MySQL.

## Files
- `schema.sql`: tables + keys + indexes
- `sample_data_sql`: sample records
- `views.sql`: reusable analytic views
- `recommendation_queries.sql`: recommendation queries + stored procedures

## MySQL Version Compatibility
- Manual Query 4/5 use `WITH` and `ROW_NUMBER()` (best with MySQL 8.0+).
- Stored procedures in `recommendation_queries.sql` are written to work on both MySQL 5.7 and 8.0.

## One-by-One Setup Steps
1. Open MySQL Workbench and connect to local server.
2. Run:
   ```sql
   CREATE DATABASE movie_rec;
   USE movie_rec;
   ```
3. Open `schema.sql` in Workbench and run full script.
4. Open `sample_data_sql` and run full script.
5. Open `views.sql` and run full script.
6. Open `recommendation_queries.sql` and run full script.

## Verify Data
Run these checks:

```sql
USE movie_rec;
SELECT COUNT(*) AS users_count FROM users;
SELECT COUNT(*) AS movies_count FROM movies;
SELECT COUNT(*) AS ratings_count FROM ratings;
SELECT COUNT(*) AS watch_count FROM watch_history;
```

## Run Recommendations (Procedure)
```sql
USE movie_rec;
CALL sp_recommend_by_genre(2, 2);
CALL sp_recommend_by_similar_users(2, 4);
```

## Demo Query Shortlist
```sql
SELECT *
FROM vw_movie_rating_summary
ORDER BY avg_rating DESC, total_ratings DESC
LIMIT 5;

SELECT *
FROM vw_popular_movies
ORDER BY total_watches DESC, avg_rating DESC
LIMIT 5;

SELECT genre_name, avg_genre_rating
FROM vw_user_genre_preference
WHERE user_id = 2
ORDER BY avg_genre_rating DESC;
```

## Notes
- If result set is small/empty, add more rows in `ratings` and `watch_history`.
- Re-run order after reset: `schema.sql` -> `sample_data_sql` -> `views.sql` -> `recommendation_queries.sql`.