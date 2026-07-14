-- Understanding the data
use ig_clone;
SHOW tables;

DESCRIBE users;
DESCRIBE photos;
DESCRIBE comments;
DESCRIBE likes;
DESCRIBE follows;
DESCRIBE tags;
DESCRIBE photo_tags;

SELECT * FROM users LIMIT 10;
SELECT * FROM photos LIMIT 10;
SELECT * FROM comments LIMIT 10;
SELECT * FROM likes LIMIT 10;
SELECT * FROM follows LIMIT 10;
SELECT * FROM tags LIMIT 10;
SELECT * FROM photo_tags LIMIT 10;

SELECT COUNT(*) FROM users;
SELECT COUNT(*) FROM photos;
SELECT COUNT(*) FROM comments;
SELECT COUNT(*) FROM likes;
SELECT COUNT(*) FROM follows;
SELECT COUNT(*) FROM tags;
SELECT COUNT(*) FROM photo_tags;

-- Objective Question 1

SELECT
    SUM(id IS NULL) AS id_nulls,
    SUM(username IS NULL) AS username_nulls,
    SUM(created_at IS NULL) AS created_at_nulls
FROM users;

SELECT
    SUM(id IS NULL) AS id_nulls,
    SUM(image_url IS NULL) AS image_url_nulls,
    SUM(user_id IS NULL) AS user_id_nulls,
    SUM(created_dat IS NULL) AS created_dat_nulls
FROM photos;

SELECT
    SUM(id IS NULL) AS id_nulls,
    SUM(comment_text IS NULL) AS comment_text_nulls,
    SUM(user_id IS NULL) AS user_id_nulls,
    SUM(photo_id IS NULL) AS photo_id_nulls,
    SUM(created_at IS NULL) AS created_at_nulls
FROM comments;

SELECT
    SUM(user_id IS NULL) AS user_id_nulls,
    SUM(photo_id IS NULL) AS photo_id_nulls,
    SUM(created_at IS NULL) AS created_at_nulls
FROM likes;

SELECT
    SUM(follower_id IS NULL) AS follower_id_nulls,
    SUM(followee_id IS NULL) AS followee_id_nulls,
    SUM(created_at IS NULL) AS created_at_nulls
FROM follows;

SELECT
    SUM(id IS NULL) AS id_nulls,
    SUM(tag_name IS NULL) AS tag_name_nulls,
    SUM(created_at IS NULL) AS created_at_nulls
FROM tags;

SELECT
    SUM(photo_id IS NULL) AS photo_id_nulls,
    SUM(tag_id IS NULL) AS tag_id_nulls
FROM photo_tags;

SELECT
    username,
    COUNT(*) AS duplicate_count
FROM users
GROUP BY username
HAVING COUNT(*) > 1;

SELECT
    user_id,
    photo_id,
    COUNT(*) AS duplicate_count
FROM likes
GROUP BY user_id, photo_id
HAVING COUNT(*) > 1;

SELECT
    follower_id,
    followee_id,
    COUNT(*) AS duplicate_count
FROM follows
GROUP BY follower_id, followee_id
HAVING COUNT(*) > 1;

SELECT
    tag_name,
    COUNT(*) AS duplicate_count
FROM tags
GROUP BY tag_name
HAVING COUNT(*) > 1;

SELECT
    photo_id,
    tag_id,
    COUNT(*) AS duplicate_count
FROM photo_tags
GROUP BY photo_id, tag_id
HAVING COUNT(*) > 1;

-- Objective question 2

WITH user_activity as (
select
user_id,
count(*) as total_posts
from photos
group by user_id),

likes_activity as (
select
user_id,
count(*) as total_likes
from likes
group by user_id),

comment_activity as (
select
user_id,
count(*) as total_comments
from comments
group by user_id)

select 
u.id as user_id,
u.username as username,
coalesce(ua.total_posts,0) as total_posts,
coalesce(l.total_likes,0) as total_likes,
coalesce(c.total_comments,0) as total_comments,
coalesce(ua.total_posts,0) + coalesce(l.total_likes,0) + coalesce(c.total_comments,0) as total_interaction
from
users u 
left join
user_activity ua on u.id = ua.user_id
left join
likes_activity l on u.id = l.user_id
left join
comment_activity c on u.id = c.user_id
order by total_interaction desc;

-- Objective Question 3

with count_of_tags as (select
p.id as photo_id,
count(pt.tag_id) as count_tags_per_photo
from photos p 
left join 
photo_tags pt on p.id = pt.photo_id
group by p.id)

select avg(count_tags_per_photo) as average_number_of_tags_per_posts
from count_of_tags;

-- Objective Question 4

with likes_received as (
select
p.user_id,
count(l.user_id) as total_likes_received
from 
photos p 
left join likes l on p.id = l.photo_id
group by p.user_id),

comments_received as (
select
p.user_id,
count(c.id) as total_comments_received
from 
photos p 
left join comments c on p.id = c.photo_id
group by p.user_id),

post_count as (
select
user_id,
COUNT(*) as total_posts
from photos
group by user_id
),

engagement_summary as (
select
u.id as user_id,
u.username,
COALESCE(pc.total_posts, 0) AS total_posts,
COALESCE(lr.total_likes_received, 0) AS total_likes_received,
COALESCE(cr.total_comments_received, 0) AS total_comments_received,
COALESCE(lr.total_likes_received, 0) + COALESCE(cr.total_comments_received, 0) AS total_engagement,
ROUND((COALESCE(lr.total_likes_received, 0) + COALESCE(cr.total_comments_received, 0)) / COALESCE(pc.total_posts, 1),2) AS engagement_rate
from users u
left join post_count pc
on u.id = pc.user_id
left join likes_received lr
on u.id = lr.user_id
left join comments_received cr
on u.id = cr.user_id
where COALESCE(pc.total_posts, 0) > 0
)

select
    user_id,
    username,
    total_posts,
    total_likes_received,
    total_comments_received,
    total_engagement,
    engagement_rate,
    dense_rank() over (order by engagement_rate desc) AS engagement_rank
from engagement_summary
order by engagement_rank, total_engagement desc
limit 10;

-- Objective Question 5

with followers_cte as (
select
u.id as user_id,
u.username as username,
count(f.followee_id) as total_followers
from 
users u 
left join
follows f on u.id = f.followee_id
group by u.id, u.username),

following_cte as (
select
u.id as user_id,
u.username as username,
count(f.follower_id) as total_following
from 
users u 
left join
follows f on u.id = f.follower_id
group by u.id, u.username)

select
    f.user_id,
    f.username,
    f.total_followers,
    fc.total_following
from followers_cte f
join following_cte fc
on f.user_id = fc.user_id
order by f.total_followers desc, fc.total_following desc;

-- Objective Question 6

with likes_received as (
select
p.user_id,
count(l.user_id) as total_likes_received
from 
photos p 
left join likes l on p.id = l.photo_id
group by p.user_id),

comments_received as (
select
p.user_id,
count(c.id) as total_comments_received
from 
photos p 
left join comments c on p.id = c.photo_id
group by p.user_id),

post_count as (
select
user_id,
COUNT(*) as total_posts
from photos
group by user_id
),

engagement_summary as (
select
u.id as user_id,
u.username,
COALESCE(pc.total_posts, 0) AS total_posts,
COALESCE(lr.total_likes_received, 0) AS total_likes_received,
COALESCE(cr.total_comments_received, 0) AS total_comments_received,
COALESCE(lr.total_likes_received, 0) + COALESCE(cr.total_comments_received, 0) AS total_engagement,
ROUND((COALESCE(lr.total_likes_received, 0) + COALESCE(cr.total_comments_received, 0)) / COALESCE(pc.total_posts, 1),2) AS engagement_rate
from users u
left join post_count pc
on u.id = pc.user_id
left join likes_received lr
on u.id = lr.user_id
left join comments_received cr
on u.id = cr.user_id
where COALESCE(pc.total_posts, 0) > 0
)

select
    user_id,
    username,
    total_posts,
    total_likes_received,
    total_comments_received,
    total_engagement,
    engagement_rate
from engagement_summary
order by engagement_rate desc
limit 10;

-- Objective Question 7

select
u.id AS user_id,
u.username
from users u
left join likes l
on u.id = l.user_id
where l.user_id is null;

-- Objective Question 8

with hashtag_engagement as (
select
t.id as tag_id,
t.tag_name,
count(distinct pt.photo_id) as number_of_posts,
count(distinct l.user_id, l.photo_id) as total_likes,
count(distinct c.id) as total_comments,
count(distinct l.user_id, l.photo_id) +
count(distinct c.id) as total_engagement
from tags t
join photo_tags pt on t.id = pt.tag_id
join photos p on pt.photo_id = p.id
left join likes l on p.id = l.photo_id
left join comments c on p.id = c.photo_id
group by t.id, t.tag_name)

select
tag_name,
number_of_posts,    
total_likes,
total_comments,
total_engagement,
round(total_engagement / number_of_posts, 2) as engagement_per_post
from hashtag_engagement
order by engagement_per_post desc;

-- Objective Question 9

with hashtag_activity as (
select t.tag_name,
count(distinct pt.photo_id) as total_posts,
count(distinct l.user_id, l.photo_id) as total_likes,
count(distinct c.id) as total_comments
from tags t
join photo_tags pt on t.id = pt.tag_id
left join likes l on pt.photo_id = l.photo_id
left join comments c on pt.photo_id = c.photo_id
group by t.tag_name)

select
tag_name,
total_posts,
total_likes,
total_comments,
total_likes + total_comments AS total_engagement,
round((total_likes + total_comments) / total_posts,2) as engagement_per_post
from hashtag_activity
order by engagement_per_post desc;

-- Objective Question 10

with likes_received as (
select
p.user_id,
count(l.user_id) as total_likes_received
from 
photos p 
left join likes l on p.id = l.photo_id
group by p.user_id),

comments_received as (
select
p.user_id,
count(c.id) as total_comments_received
from 
photos p 
left join comments c on p.id = c.photo_id
group by p.user_id),

tags_added as (
select
p.user_id,
count(pt.tag_id) as tag_count
from photos p
left join
photo_tags pt on p.id = pt.photo_id
group by p.user_id)

select
u.id as user_id,
u.username,
coalesce(lr.total_likes_received, 0) as total_likes_received,
coalesce(cr.total_comments_received, 0) as total_comments_received,
coalesce(ta.tag_count, 0) as total_photo_tags
from users u
left join likes_received lr ON u.id = lr.user_id
left join comments_received cr ON u.id = cr.user_id
left join tags_added ta ON u.id = ta.user_id
order by total_likes_received DESC, total_comments_received DESC;

-- Objective Question 11

with likes_received_month as (
select
p.user_id,
count(l.user_id) as total_likes
from photos p
left join likes l on p.id = l.photo_id
    where year(l.created_at) = 2026
      AND month(l.created_at) = 6
    group by p.user_id
),

comments_received_month as (
select
p.user_id,
count(c.id) as total_comments
from photos p
left join comments c on p.id = c.photo_id
where year(c.created_at) = 2026
      AND month(c.created_at) = 6
group by p.user_id
),

engagement_summary as (
select
u.id as user_id,
u.username,
coalesce(l.total_likes, 0) AS total_likes,
coalesce(c.total_comments, 0) AS total_comments,
coalesce(l.total_likes, 0) + coalesce(c.total_comments, 0) AS total_engagement
from users u
left join likes_received_month l on u.id = l.user_id
left join comments_received_month c on u.id = c.user_id
)

select
user_id,
username,
total_likes,
total_comments,
total_engagement,
dense_rank() over (order by total_engagement desc) AS engagement_rank
from engagement_summary
order by engagement_rank;

-- Objective Question 12

with likes_per_hashtag as (
select
t.id AS tag_id,
t.tag_name,
count(DISTINCT pt.photo_id) AS total_posts,
count(l.user_id) AS total_likes,
round(count(l.user_id) / count(DISTINCT pt.photo_id), 2) AS avg_likes_per_post
from tags t
join photo_tags pt on t.id = pt.tag_id
join photos p on pt.photo_id = p.id
left join likes l on p.id = l.photo_id
group by t.id, t.tag_name
)

select
tag_name,
total_posts,
total_likes,
avg_likes_per_post
from likes_per_hashtag
order by avg_likes_per_post desc;

-- Objective question 13

select
u1.id AS follower_id,
u1.username AS follower_username,
u2.id AS followee_id,
u2.username AS followee_username,
f1.created_at AS follower_started_at,
f2.created_at AS followee_started_at
from follows f1
join follows f2 on f1.follower_id = f2.followee_id and f1.followee_id = f2.follower_id
join users u1 on f1.follower_id = u1.id
join users u2 on f1.followee_id = u2.id
where f1.created_at > f2.created_at
order by f1.created_at;

-- Subjective Question 1

-- Analysis done from previous objective question's tables

-- Subjective Question 2

with post_activity as (
select
user_id,
count(*) AS total_posts
from photos
group by user_id
),

like_activity as (
select
user_id,
count(*) AS total_likes_given
from likes
group by user_id
),

comment_activity as (
select
user_id,
count(*) AS total_comments_made
from comments
group by user_id
)

select
u.id AS user_id,
u.username,
COALESCE(p.total_posts,0) AS total_posts,
COALESCE(l.total_likes_given,0) AS total_likes_given,
COALESCE(c.total_comments_made,0) AS total_comments_made,
COALESCE(p.total_posts,0) + COALESCE(l.total_likes_given,0) + COALESCE(c.total_comments_made,0) AS total_activity,
CASE
	WHEN COALESCE(p.total_posts,0)=0
	AND COALESCE(l.total_likes_given,0)=0
	AND COALESCE(c.total_comments_made,0)=0
	THEN 'Completely Inactive'
	WHEN COALESCE(p.total_posts,0)=0
	AND ( COALESCE(l.total_likes_given,0)>0 OR COALESCE(c.total_comments_made,0)>0)
	THEN 'Consumer Only'
	WHEN COALESCE(p.total_posts,0)>0
	AND COALESCE(l.total_likes_given,0)=0
	AND COALESCE(c.total_comments_made,0)=0
	THEN 'Creator Only'
    ELSE 'Active User'
END AS activity_status
from users u
left join post_activity p
on u.id = p.user_id
left join like_activity l
on u.id = l.user_id
left join comment_activity c
on u.id = c.user_id
order by total_activity ASC, total_posts ASC;

-- Subjective Question 3

with hashtag_performance as (
select
t.tag_name,
COUNT(DISTINCT pt.photo_id) AS total_posts,
COUNT(DISTINCT CONCAT(l.user_id, '-', l.photo_id)) AS total_likes,
COUNT(DISTINCT c.id) AS total_comments,
COUNT(DISTINCT CONCAT(l.user_id, '-', l.photo_id))
+ COUNT(DISTINCT c.id) AS total_engagement,
ROUND((COUNT(DISTINCT CONCAT(l.user_id, '-', l.photo_id)) + COUNT(DISTINCT c.id)) / COUNT(DISTINCT pt.photo_id),2) AS avg_engagement_per_post
from tags t
join photo_tags pt
on t.id = pt.tag_id
left join likes l
on pt.photo_id = l.photo_id
left join comments c
on pt.photo_id = c.photo_id
group by t.id, t.tag_name)

select *
from hashtag_performance
order by avg_engagement_per_post desc;

-- Subjective Question 4

select
hour(created_dat) AS posting_hour,
count(*) AS total_posts
from photos
group by hour(created_dat)
order by total_posts DESC;

-- Subjective Question 5

with followers_cte as (
select
followee_id AS user_id,
count(*) AS total_followers
from follows
group by followee_id
),

likes_received AS (
select
p.user_id,
count(l.user_id) AS total_likes_received
from photos p
left join likes l
on p.id = l.photo_id
group by p.user_id
),

comments_received AS (
select
p.user_id,
count(c.id) AS total_comments_received
from photos p
left join comments c
on p.id = c.photo_id
group by p.user_id
),

post_count AS (
select
user_id,
count(*) AS total_posts
from photos
group by user_id
),

influencer_scorecard AS (
select
u.id AS user_id,
u.username,
COALESCE(pc.total_posts,0) AS total_posts,
COALESCE(f.total_followers,0) AS total_followers,
COALESCE(l.total_likes_received,0) AS total_likes_received,
COALESCE(c.total_comments_received,0) AS total_comments_received,
COALESCE(l.total_likes_received,0) + COALESCE(c.total_comments_received,0) AS total_engagement,
ROUND((COALESCE(l.total_likes_received,0) + COALESCE(c.total_comments_received,0)) /NULLIF(pc.total_posts,0),2) AS engagement_rate
from users u
left join post_count pc
on u.id = pc.user_id
left join followers_cte f
on u.id = f.user_id
left join likes_received l
on u.id = l.user_id
left join comments_received c
on u.id = c.user_id
where COALESCE(pc.total_posts,0) >= 5
)

select
    user_id,
    username,
    total_posts,
    total_followers,
    total_likes_received,
    total_comments_received,
    total_engagement,
    engagement_rate,
    dense_rank() over (order by total_engagement DESC, engagement_rate DESC) AS influencer_rank
from influencer_scorecard
order by influencer_rank;

-- Subjective Question 6

with likes_received AS (
select
p.user_id,
count(l.user_id) AS total_likes_received
from photos p
left join likes l
on p.id = l.photo_id
group by p.user_id
),

comments_received AS (
select
p.user_id,
count(c.id) AS total_comments_received
from photos p
left join comments c
on p.id = c.photo_id
group by p.user_id
),

post_count AS (
select
user_id,
count(*) AS total_posts
from photos
group by user_id
),

like_activity AS (
select
user_id,
count(*) AS likes_given
from likes
group by user_id
),

comment_activity AS (
select
user_id,
count(*) AS comments_made
from comments
group by user_id
)

select
u.id,
u.username,
COALESCE(pc.total_posts,0) AS total_posts,
COALESCE(lr.total_likes_received,0) + COALESCE(cr.total_comments_received,0) AS total_engagement,
COALESCE(la.likes_given,0) AS likes_given,
COALESCE(ca.comments_made,0) AS comments_made,
CASE
WHEN COALESCE(pc.total_posts,0) >= 8
AND (COALESCE(lr.total_likes_received,0)+COALESCE(cr.total_comments_received,0)) >= 500
THEN 'Influencer'
WHEN COALESCE(pc.total_posts,0) >=5
THEN 'Active Creator'
WHEN COALESCE(pc.total_posts,0)=0
AND (COALESCE(la.likes_given,0)>0 OR COALESCE(ca.comments_made,0)>0)
THEN 'Consumer'
WHEN COALESCE(pc.total_posts,0)=0 AND COALESCE(la.likes_given,0)=0 AND COALESCE(ca.comments_made,0)=0
THEN 'Inactive'
ELSE 'Casual User'
END AS user_segment
from users u
left join post_count pc
on u.id=pc.user_id
left join likes_received lr
on u.id=lr.user_id
left join comments_received cr
on u.id=cr.user_id
left join like_activity la
on u.id=la.user_id
left join comment_activity ca
on u.id=ca.user_id
order by
user_segment,
total_engagement DESC;

-- Subjective Question 7

-- Answered in the doc file

-- Subjective Question 8

with followers_cte as (
select
followee_id as user_id,
count(*) as total_followers
from follows
group by followee_id
),

likes_received as (
select
p.user_id,
count(l.user_id) as total_likes_received
from photos p
left join likes l
on p.id = l.photo_id
group by p.user_id
),

comments_received as (
select
p.user_id,
count(c.id) as total_comments_received
from photos p
left join comments c
on p.id = c.photo_id
group by p.user_id
),

post_count as (
select
user_id,
count(*) as total_posts
from photos
group by user_id
),

brand_ambassador_scorecard as (
select
u.id as user_id,
u.username,
coalesce(pc.total_posts,0) as total_posts,
coalesce(f.total_followers,0) as total_followers,
coalesce(l.total_likes_received,0) as total_likes_received,
coalesce(c.total_comments_received,0) as total_comments_received,
coalesce(l.total_likes_received,0) + coalesce(c.total_comments_received,0) as total_engagement,
round(
(coalesce(l.total_likes_received,0) + coalesce(c.total_comments_received,0)) / nullif(pc.total_posts,0),
2
) as engagement_rate
from users u
left join post_count pc
on u.id = pc.user_id
left join followers_cte f
on u.id = f.user_id
left join likes_received l
on u.id = l.user_id
left join comments_received c
on u.id = c.user_id
where coalesce(pc.total_posts,0) >= 5
)

select
*,
dense_rank() over (
order by
total_engagement desc,
engagement_rate desc,
total_posts desc
) as brand_ambassador_rank
from brand_ambassador_scorecard
order by brand_ambassador_rank;

-- Subjective question 9 and 10 answered in the docx file
