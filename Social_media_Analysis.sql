-- Objective Questions:
-- Question no1
-- Fetching the Database tables
use ig_clone;
select * from photos;
select * from follows;
select * from likes ;
select * from photo_tags;
select * from tags ;
select * from users;
select * from comments;

-- Checking Null values  or missing values 
select * from photos 
where id is null  or image_url is null 
or user_id is null
 or created_dat is null;

select *  from follows
where follower_id is null  or followee_id is null 
 or created_at is null;
 
 
select *  from likes 
where user_id is null  or photo_id is null 
 or created_at is null;
 
select * from photo_tags
where photo_id is null  or tag_id is null;

select * from tags 
where id is null  or tag_name is null or created_at is null;
select * from users
where id is null  or username is null or created_at is null;

select * from comments
where id is null or comment_text is null or user_id is null or photo_id is null or created_at is null;

--   --Checking duplicate values  
select id , image_url , count(*)  from photos 
group by id , image_url  having count(*)>1;

select follower_id, followee_id  , created_at , count(*) from follows
group by follower_id, followee_id  , created_at having count(*)>1;

select user_id, photo_id, created_at, count(*)  from likes 
group by user_id, photo_id, created_at having count(*)>1;

select photo_id, tag_id,count(*) from photo_tags
group by photo_id, tag_id having count(*)>1;

select id, tag_name, created_at, count(*) from tags
group by id, tag_name,created_at having count(*)>1;

select id, username, created_at, count(*) from users
group by id, username, created_at having count(*)>1;

select *, count(*) from comments
group by  id, comment_text, user_id, photo_id, created_at having count(*)>1;

-- Question no2
select u.id , u.username, count( distinct p.id) as NoOfPosts, 
count(distinct l.photo_id) as NoOFLikes, 
count( distinct c.id) as NoOfComments  
from  comments c 
inner join photos p 
on c.user_id = p.user_id inner join likes l 
on l.user_id = p.user_id 
inner join users u on u.id = p.user_id 
group by u.id, u.username order by u.id;
 -- Question 3 
select p.id as Post_id, round(count(pt.tag_id)/count(distinct p.id),2) as Average_tags 
 from photo_tags pt 
right join photos p 
 on p.id = pt.photo_id 
 group by p.id  order by p.id; 

 
 -- Question 4 
with cte1 as (select u.id as user_id, 
count(distinct c.id) as NumberOFComments, 
count(distinct l.photo_id) as NumberOFLikes from users u
 join comments c 
on u.id = c.user_id 
 join likes l 
on u.id = l.user_id 
 join photos pt
 on pt.user_id = l.photo_id 
 group by u.id),
 cte2 as (select u.id as user_id, count(distinct p.id) as NumberOfPosts from users u join photos p  
 on p.user_id = u.id
 group by u.id)  
 select c1.User_id,
  round((c1.NumberOFComments+c1.NumberOfLikes)/c2.numberOfPosts,2) as engagement_rates,
  rank() over(order by round((c1.NumberOFComments+c1.NumberOfLikes)/c2.numberOfPosts,2)  desc) rnk
 from cte1 c1 join
 cte2 c2 
on c1.user_id = c2.user_id ;
 
--  Question 5 
with cte1 as (select u.id, count(f.follower_id) as NumberOf_follower  from users u 
 join follows f 
on u.id = f.followee_id 
group by u.id),
cte2 as (select u.id,  count(distinct f.followee_id) as NumberOf_following  from users u 
join follows f 
on u.id = f.follower_id 
group by u.id)
select c1.id as User_id, coalesce(NumberOf_following,0) as NumberOf_following, NumberOf_follower from cte1 c1 left join cte2 c2
on c1.id=c2.id
union
select c1.id as User_id, coalesce(NumberOf_following,0) as NumberOf_following , NumberOf_follower from cte1 c1 left join cte2 c2
on c1.id=c2.id


group by User_id; 





-- Question 6 
WITH post_engagement AS (
    SELECT 
        p.user_id,
        p.id AS post_id,
        COUNT(DISTINCT c.id) AS num_comments,
        COUNT(DISTINCT l.photo_id) AS num_likes,
        (COUNT(DISTINCT c.id) + COUNT(DISTINCT l.photo_id)) AS total_engagement
    FROM photos p
    LEFT JOIN comments c ON p.id = c.photo_id
    LEFT JOIN likes l ON p.id = l.photo_id
    GROUP BY p.user_id, p.id
)
SELECT 
    user_id,
    ROUND(AVG(total_engagement), 2) AS avg_engagement_per_post
FROM post_engagement
GROUP BY user_id
ORDER BY avg_engagement_per_post DESC;


-- Question 7

select id as user_id from users
 where id not in (select user_id from likes);
 
--  Question 8
-- Part 1
select pt.tag_id , t.tag_name, count(distinct pt.photo_id) as NumberOFPosts from photo_tags pt
join tags t on pt.tag_id=t.id
group by pt.tag_id , t.tag_name order by  NumberOFPosts desc;

-- Part 2 
select pt.photo_id, count( distinct l.user_id) as NumberOfLikes, count(distinct c.id) as NumberOFComments  from photo_tags pt 
join likes l on pt.photo_id = l.photo_id 
join comments c on c.photo_id = pt.photo_id 
group by pt.photo_id  order by NumberOFlikes desc, numberOFcomments  desc  limit 5; 

-- Part 3 
with cte1 as (select pt.photo_id, count( distinct l.user_id) as NumberOfLikes, count(distinct c.id) as NumberOFComments  from photo_tags pt 
join likes l on pt.photo_id = l.photo_id 
join comments c on c.photo_id = pt.photo_id 
group by pt.photo_id  order by NumberOFlikes desc, numberOFcomments  desc  limit 5)

select c1.photo_id,t.id, t.tag_name from  cte1 c1 join photo_tags pt on c1.photo_id = pt.photo_id join tags t on pt.tag_id = t.id order by t.id;

-- Question 9
--  Senerio 1
select pt.photo_id, count( distinct pt.tag_id) as NumberOFTags , count(distinct c.id) as NumberOFComments, count(distinct l.user_id) as NumberOFLikes  from photo_tags pt 
join likes l on pt.photo_id = l.photo_id
join comments c on c.photo_id = pt.photo_id 
group by pt.photo_id order by NumberOfTags desc;


-- senerio 2
with cte1 as (select u.id, p.id as Post_id , 
  count(distinct  c.id) as NumberOFComments,  
 count( distinct l.photo_id) as NumberOfLikes ,  count(distinct pt.tag_id) as NumberOfTags from users u 

join comments c on u.id = c.user_id 
 join likes l on u.id = l.user_id 
 join photos p on u.id = p.user_id 
 join photo_tags pt on pt.photo_id = l.photo_id
group by u.id, p.id),
cte2 as (select u.id as user_id, count(distinct p.id) as numberOFPosts from users u join photos p  
 on p.user_id = u.id
 group by u.id) 
 
select c1.id as user_id , round(sum((c1.numberOFcomments+c1.numberOFLikes)/c2.numberOFPosts),2) as Avg_Engagement_rate , sum( c1.NumberOfTags)as NumberOfTags  from cte1 c1 join cte2 c2 on c1.id = c2.user_id
group by user_id order by Avg_Engagement_rate desc;


--  Question 10
with cte1 as (select u.id as user_id, count(distinct c.id) as NumberOFComments, count(distinct l.photo_id) as NumberOFLikes   from users u 
 join comments c 
 on u.id = c.user_id 
 join likes l on 
 l.user_id = u.id
 group by u.id),
 
  cte2 as (select p1.user_id, p1.id as photo_id, Q.total_tags from photos p1 join 
 (select p.id as Photo_id , count(distinct ph.tag_id) as total_tags from photos p join photo_tags ph
 on p.id = ph.photo_id
group by p.id) as Q on Q.Photo_id = p1.id)

select c1.user_id, c1.NumberOFComments, c1. NumberOfLikes, sum(c2.total_tags) as total_tags from cte1 c1 join cte2 c2 on c1.user_id = c2.user_id
group by c1.user_id;

-- Question 11 
with cte1 as(select u.id as user_id, coalesce(month(c.created_at),"N/A") as Month, count(distinct c.id) as NumberOFComments, 
count(distinct l.photo_id) as NumberOFLikes from users u
 left join comments c 
on u.id = c.user_id 
 left join likes l 
on u.id = l.user_id 
 left join photos pt
 on pt.user_id = l.photo_id 
 group by u.id,month)
 select  distinct user_id , month , NumberOfComments+NumberOFlikes as Total_engagements , 
 rank() over(order by NumberOfComments+NumberOFlikes desc) as rnk from cte1;

-- Question 12 

with cte1 as (select pt.tag_id , count(distinct pt.photo_id) as Per_post_count from photo_tags pt join likes l 
on pt.photo_id = l.photo_id group by pt.tag_id),

cte2 as ( select pt.tag_id, count(l.photo_id) as NumberOfLikes from photo_tags pt 
join likes l 
on pt.photo_id = l.photo_id
group by pt.tag_id)

select c1.tag_id, round(c2.NumberOflikes/c1.Per_post_count,2) as Avg_likes from cte1  c1 join cte2 c2 
on c1.tag_id = c2.tag_id order by c2.NumberOflikes/c1.Per_post_count desc limit 1;


-- Question 13 
select  distinct f1.follower_id  from follows f1 
join follows f2 on f1.created_at< f2.created_at;

-- Subjective Questions 
-- Q.1. Based on user engagement and activity levels, which users would you consider the most loyal or valuable? 
-- How would you reward or incentivize these users?	

with cte1 as (select u.id as UserId, count(distinct l.photo_id) as NumberOFLikes,
count(distinct c.photo_id)as NumberOFComments,
count(distinct p.id) as NumberOFPosts  from Users u 
join comments c 
on u.id = c.user_id 
join likes l 
on u.id = l.user_id
join photos p 
on p.user_id = u.id
group by u.id
)

select UserID, NumberOFLikes, 
NumberOFPosts, NumberOFComments, 
round((NumberOFLikes+NumberOFComments)/NumberOFPosts,2) as Engagement_rate
 from cte1
order by engagement_rate desc, NumberOFPosts desc, NumberOFLikes desc, NumberOFComments desc;


--  Subjective Q2. For inactive users, what strategies would you recommend to
--  re-engage them and encourage them to start posting or engaging again?

Select u.id from Users u 
where u.id not in (select l.user_id from likes l)  and
 u.id not in (select c.user_id from comments c)
and 
u.id not in (select p.user_id from photos p);

-- Q3. Which hashtags or content topics have the highest engagement rates? 
-- How can this information guide content strategy and ad campaigns?

with cte1 as (select p1.photo_id ,p1.tag_id, q.NumberOFComments, q2.numberOFLikes, q3.NumberOFPosts from photo_tags p1 join (

select c.photo_id, count(distinct c.id) as NumberOFComments from comments c 
group by  c.photo_id) as Q on Q.photo_id = p1.photo_id join 

(select l.photo_id, count(distinct l.user_id) as numberOFLikes from likes l
group by l.photo_id) as Q2 on Q2.photo_id = p1.photo_id join 

(select p.tag_id, count(distinct p.photo_id) as NumberOFPosts from photo_tags p
group by p.tag_id) as Q3 on Q3.tag_id = p1.tag_id),


cte2 as (select tag_id, sum(NumberOFComments) as Total_comments, sum(numberOFLikes)as Total_likes , NumberOfPosts as Total_posts from cte1 
group by tag_id)

select c2.tag_id,t.tag_name , round((c2.Total_likes+c2.total_comments)/c2.Total_posts,2) as Engagement_rate from cte2 c2 join tags t on  c2.tag_id = t.id
order by engagement_rate desc;

-- Subjective Q4
-- Q4.Are there any patterns or trends in user engagement based on demographics (age, location, gender) or posting times?
--  How can these insights inform targeted marketing campaigns? -- 
select * from users;
select * from photos;

-- Subjective Q5
-- Based on follower counts and engagement rates, 
-- which users would be ideal candidates for influencer marketing campaigns? 

with cte1 as (select u.id as UserId, count(distinct l.photo_id) as NumberOFLikes,
count(distinct c.photo_id)as NumberOFComments,
count(distinct p.id) as NumberOFPosts  from Users u 
join comments c 
on u.id = c.user_id 
join likes l 
on u.id = l.user_id
join photos p 
on p.user_id = u.id
group by u.id
)

select c1.UserID, Q.Followers as CntOfFollowers,
round((c1.NumberOFLikes+c1.NumberOFComments)/c1.NumberOFPosts,2) as Engagement_rate
 from cte1  c1 join (select followee_id, count(distinct follower_id) as Followers from follows
group by followee_id) as Q on c1.userid = Q.followee_id
 
order by engagement_rate desc, cntoffollowers desc;

