-- =============================================== --
-- SQL Query Set for StreamDB Music Platform       --
-- =============================================== --

-- 1. Identify users who registered more than 6 months ago but have no playback records.
SELECT u.user_id, u.user_name, u.email, u.registration_date
FROM "User" u
WHERE u.registration_date < NOW() - INTERVAL '6 months'
AND NOT EXISTS (
    SELECT 1
    FROM Playback p
    WHERE p.user_id = u.user_id
); 

-- 2. List all users who follow more than 5 artists.
SELECT f.user_id, u.user_name, COUNT(f.artist_id) AS total_followed_artists
FROM Following f
JOIN "User" u ON u.user_id = f.user_id
GROUP BY f.user_id, u.user_name
HAVING COUNT(f.artist_id) > 5; 

-- 3. Calculate the total listening time of each user using song duration and playback.
SELECT u.user_id, u.user_name, SUM(s.duration) AS total_listening_time
FROM "User" u
JOIN Playback p ON u.user_id = p.user_id
JOIN Song s ON p.song_id = s.song_id
GROUP BY u.user_id, u.user_name
ORDER BY total_listening_time DESC; 

-- 4. Calculate the remaining subscription time for each user.
SELECT u.user_id, u.user_name, (sub.start_date + (sp.plan_time || ' days')::INTERVAL) AS end_date
FROM "User" u
JOIN Subscription sub ON u.user_id = sub.user_id
JOIN Subscription_Plan sp ON sub.plan_id = sp.plan_id; 

-- 5. Find users who listen to more than 5 distinct genres.
SELECT u.user_id, u.user_name, COUNT(DISTINCT c.genre_id) AS genres
FROM "User" u
JOIN Playback p ON u.user_id = p.user_id
JOIN Classification c ON p.song_id = c.song_id
GROUP BY u.user_id, u.user_name
HAVING COUNT(DISTINCT c.genre_id) > 5; 

-- 6. Identify the most listened artist in the last year for each user.
SELECT u.user_id, u.user_name, a.artist_id, a.name, COUNT(p.playback_id) AS total_plays
FROM "User" u
JOIN Playback p ON u.user_id = p.user_id
JOIN Song s ON p.song_id = s.song_id
JOIN Sung_By sb ON s.song_id = sb.song_id
JOIN Artist a ON sb.artist_id = a.artist_id
WHERE p.timestamp >= NOW() - INTERVAL '1 year'
GROUP BY u.user_id, u.user_name, a.artist_id, a.name
ORDER BY total_plays DESC; 

-- 7. List the top 5 shortest songs belonging to a specific genre (e.g., Romantic).
SELECT s.song_id, s.title, s.duration
FROM Song s
JOIN Classification c ON s.song_id = c.song_id
JOIN Genre g ON c.genre_id = g.genre_id
WHERE LOWER(g.name) = LOWER('Romantic')
ORDER BY s.duration ASC
LIMIT 5; 

-- 8. Find songs performed by more than 2 artists.
SELECT s.song_id, s.title
FROM Song s
JOIN Sung_By sb ON s.song_id = sb.song_id
GROUP BY s.song_id, s.title
HAVING COUNT(sb.artist_id) > 2; 

-- 9. Retrieve songs that have been played in every month of the year.
SELECT s.song_id, s.title
FROM Song s
JOIN Playback p ON s.song_id = p.song_id
GROUP BY s.song_id, s.title
HAVING COUNT(DISTINCT EXTRACT(MONTH FROM p.timestamp)) = 12; 

-- 10. Retrieve artists who have performed more than 3 songs.
SELECT a.artist_id, a.name, COUNT(DISTINCT sb.song_id) AS total_songs
FROM Artist a
JOIN Sung_By sb ON a.artist_id = sb.artist_id
GROUP BY a.artist_id, a.name
HAVING COUNT(DISTINCT sb.song_id) > 3; 

-- 11. Find artists whose songs have an average rating >= 4 and total number of reviews.
SELECT a.artist_id, a.name, AVG(r.rating) AS avg_rating, COUNT(*) AS total_reviews
FROM Artist a
JOIN Sung_By sb ON a.artist_id = sb.artist_id
JOIN Review r ON sb.song_id = r.song_id
GROUP BY a.artist_id, a.name
HAVING AVG(r.rating) >= 4; 

-- 12. Find the artist with the highest number of followers.
SELECT a.artist_id, a.name, COUNT(f.user_id) AS total_followers
FROM Artist a
JOIN Following f ON a.artist_id = f.artist_id
GROUP BY a.artist_id, a.name
ORDER BY total_followers DESC
LIMIT 1; 

-- 13. Count the total number of unique songs per artist.
SELECT a.artist_id, a.name, COUNT(DISTINCT sb.song_id) AS total_unique_songs
FROM Artist a
JOIN Sung_By sb ON a.artist_id = sb.artist_id
GROUP BY a.artist_id, a.name
ORDER BY total_unique_songs DESC; 

-- 14. Compute total advertisement airtime per company.
SELECT ad.company_name, SUM(ad.duration) AS total_airtime_seconds
FROM Ad_Injection ai
JOIN Advertisement ad ON ai.ad_id = ad.ad_id
GROUP BY ad.company_name
ORDER BY total_airtime_seconds DESC; 

-- 15. Identify the genre that results in the highest number of ad injections.
SELECT g.genre_id, g.name, COUNT(*) AS total_injections
FROM Ad_Injection ai
JOIN Advertisement ad ON ai.ad_id = ad.ad_id
JOIN Targeting t ON ad.ad_id = t.ad_id
JOIN Genre g ON t.genre_id = g.genre_id
GROUP BY g.genre_id, g.name
ORDER BY total_injections DESC
LIMIT 1; 

-- 16. Calculate total potential revenue from active premium users.
SELECT SUM(sp.price) AS total_premium_revenue
FROM "User" u
JOIN Subscription s ON u.user_id = s.user_id
JOIN Subscription_Plan sp ON s.plan_id = sp.plan_id
WHERE LOWER(u.user_type) = 'premium'; 

-- 17. Identify playlists containing more than 3 songs.
SELECT p.playlist_id, p.playlist_name, COUNT(ps.song_id) AS total_songs
FROM Playlist p
JOIN Playlist_Songs ps ON p.playlist_id = ps.playlist_id
GROUP BY p.playlist_id, p.playlist_name
HAVING COUNT(ps.song_id) > 3; 

-- 18. Determine peak hours of platform usage based on playback timestamps.
SELECT EXTRACT(HOUR FROM timestamp) AS hour, COUNT(*) AS total_plays
FROM Playback
GROUP BY hour
ORDER BY total_plays DESC;