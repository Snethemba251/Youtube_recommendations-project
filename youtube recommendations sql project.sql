SELECT * 
FROM `youtube recommendation dataset` 


;DROP TABLE IF EXISTS youtube_recommendations_cleaned;

CREATE TABLE youtube_recommendations_cleaned
SELECT 
    user_id,
    video_id,
    CASE 
        WHEN video_duration <= 0 THEN 1
        ELSE video_duration 
    END AS video_duration,
    CASE 
        WHEN watch_time < 0 THEN 0
        WHEN watch_time > video_duration THEN video_duration
        ELSE watch_time 
    END AS watch_time,
    CASE WHEN liked NOT IN (0,1) THEN 0 ELSE liked END AS liked,
    CASE WHEN commented NOT IN (0,1) THEN 0 ELSE commented END AS commented,
    CASE WHEN subscribed_after NOT IN (0,1) THEN 0 ELSE subscribed_after END AS subscribed_after,
    CASE WHEN recommended NOT IN (0,1) THEN 0 ELSE recommended END AS recommended,
    CASE WHEN clicked NOT IN (0,1) THEN 0 ELSE clicked END AS clicked,
    COALESCE(NULLIF(TRIM(category), ''), 'Unknown') AS category,
    COALESCE(NULLIF(TRIM(device), ''), 'Unknown') AS device,
    COALESCE(NULLIF(TRIM(watch_time_of_day), ''), 'Unknown') AS watch_time_of_day,
    timestamp,
    CASE 
        WHEN video_duration <= 0 THEN 0
        ELSE ROUND(watch_time / video_duration, 4)
    END AS watch_percent
FROM `youtube recommendation dataset`
WHERE user_id IS NOT NULL 
  AND video_id IS NOT NULL;

-- Verify the cleaning results
SELECT 
    COUNT(*) as total_cleaned_records,
    SUM(CASE WHEN video_duration <= 0 THEN 1 ELSE 0 END) as invalid_durations_remaining,
    SUM(CASE WHEN watch_time < 0 THEN 1 ELSE 0 END) as negative_watch_times_remaining,
    SUM(CASE WHEN watch_time > video_duration THEN 1 ELSE 0 END) as excess_watch_times_remaining,
    SUM(CASE WHEN category = 'Unknown' THEN 1 ELSE 0 END) as unknown_categories,
    SUM(CASE WHEN device = 'Unknown' THEN 1 ELSE 0 END) as unknown_devices
FROM youtube_recommendations_cleaned;


-- exploratory analysis 
SELECT  category,     COUNT(*) as count,   ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) 
FROM `youtube_recommendations_cleaned`), 2) as percentage 
FROM `youtube_recommendations_cleaned` GROUP BY category ORDER BY count DESC;

SELECT    device,   COUNT(*) as count,    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) 
FROM `youtube_recommendations_cleaned`), 2) as percentage 
FROM `youtube_recommendations_cleaned` GROUP BY device ORDER BY count DESC; 

 SELECT    watch_time_of_day,    COUNT(*) as count,    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) 
 FROM `youtube_recommendations_cleaned`), 2) as percentage
 FROM `youtube_recommendations_cleaned` GROUP BY watch_time_of_day ORDER BY count DESC;
 
SELECT     category,  
  AVG(watch_percent) as avg_watch_percent,  
  AVG(watch_time) as avg_watch_time,
  SUM(liked) as total_likes,    
  SUM(commented) as total_comments,   
  SUM(subscribed_after) as total_subscriptions
  FROM `youtube_recommendations_cleaned` GROUP BY category ORDER BY avg_watch_percent DESC;
  
  SELECT    device,   
  AVG(watch_percent) as avg_watch_percent,
  AVG(watch_time) as avg_watch_time,
  SUM(liked) as total_likes,
  SUM(commented) as total_comments,
  SUM(subscribed_after) as total_subscriptions
  FROM `youtube_recommendations_cleaned` GROUP BY device ORDER BY avg_watch_percent DESC;
  
  SELECT     CASE        WHEN watch_percent >= 0.9 THEN 'High Engagement (90%+)'
  WHEN watch_percent >= 0.7 THEN 'Medium Engagement (70-89%)'
  WHEN watch_percent >= 0.5 THEN 'Low Engagement (50-69%)'
  ELSE 'Very Low Engagement (<50%)'
  END as engagement_level,    
  COUNT(*) as count,    
  ROUND(AVG(liked), 2) as avg_likes,
  ROUND(AVG(commented), 2) as avg_comments,
  ROUND(AVG(subscribed_after), 2) as avg_subscriptions 
  FROM `youtube_recommendations_cleaned` GROUP BY engagement_level ORDER BY count DESC;


 

