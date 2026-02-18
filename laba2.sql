--2

TRUNCATE TABLE users, blogs, posts, comments, subscriptions, likes RESTART IDENTITY CASCADE;



INSERT INTO users (user_name, age, user_created_at) VALUES
('Alexey Smirnov', 25, NOW() - INTERVAL '2 months'),
('Maria Ivanova', 19, NOW() - INTERVAL '1 month'),
('Dmitry Petrov', 34, NOW() - INTERVAL '3 weeks'),
('Elena Sokolova', 22, NOW() - INTERVAL '2 weeks'),
('Sergey Popov', 45, NOW() - INTERVAL '1 week'),
('Olga Morozova', 29, NOW() - INTERVAL '5 days'),
('Ivan Kuznetsov', 18, NOW() - INTERVAL '3 days'),
('Tatiana Novikova', 31, NOW() - INTERVAL '1 day'),
('Pavel Volkov', 40, NOW() - INTERVAL '12 hours'),
('Ekaterina Zaytseva', 27, NOW());



INSERT INTO blogs (blog_name, user_id, blog_created_at) VALUES
('Alexey IT Blog', 1, NOW() - INTERVAL '2 months'),
('Maria Cooking', 2, NOW() - INTERVAL '1 month'),
('Dmitry Cars', 3, NOW() - INTERVAL '3 weeks'),
('Sergey Politics', 5, NOW() - INTERVAL '1 week'),
('Olga Travel', 6, NOW() - INTERVAL '5 days'),
('Ivan Games', 7, NOW() - INTERVAL '3 days'),
('Tatiana Art', 8, NOW() - INTERVAL '1 day'),
('Pavel Fishing', 9, NOW() - INTERVAL '12 hours'),
('Alexey LifeHacks', 1, NOW() - INTERVAL '1 month'),
('Sergey History', 5, NOW() - INTERVAL '2 days');



INSERT INTO posts (post_text, blog_id, post_created_at) VALUES
('Hello World! My first code.', 1, NOW() - INTERVAL '1 month'),
('How to cook spicy soup.', 2, NOW() - INTERVAL '3 weeks'),
('Bought a new BMW today.', 3, NOW() - INTERVAL '2 weeks'),
('Election results discussion.', 4, NOW() - INTERVAL '6 days'),
('Trip to Paris was amazing!', 5, NOW() - INTERVAL '4 days'),
('Review of Cyberpunk 2077.', 4, NOW() - INTERVAL '2 days'),
('Sketching basic shapes.', 7, NOW() - INTERVAL '1 day'),
('Big fish catched yesterday!', 3, NOW() - INTERVAL '10 hours'),
('Postgres database optimization tips.', 1, NOW() - INTERVAL '5 hours'),
('Why I love history.', 10, NOW() - INTERVAL '1 hour');



INSERT INTO comments (comment_text, user_id, post_id, comment_created_at) VALUES
('Great start, Alex!', 2, 1, NOW() - INTERVAL '29 days'),
('Show us the code please.', 3, 1, NOW() - INTERVAL '28 days'),
('Looks yummy!', 4, 2, NOW() - INTERVAL '20 days'),
('Cool car bro.', 1, 3, NOW() - INTERVAL '13 days'),
('Paris is dirty tbh.', 5, 5, NOW() - INTERVAL '3 days'),
('Wait for patches.', 2, 6, NOW() - INTERVAL '1 day'),
('Nice drawing.', 4, 7, NOW() - INTERVAL '20 hours'),
('Wow, huge fish!', 4, 8, NOW() - INTERVAL '5 hours'),
('Thanks for the tips!', 7, 9, NOW() - INTERVAL '1 hour'),
('Me too.', 9, 10, NOW() - INTERVAL '30 minutes');



INSERT INTO subscriptions (user_id, blog_id, subscription_created_at) VALUES
(4, 1, NOW() - INTERVAL '10 days'),
(4, 2, NOW() - INTERVAL '10 days'),
(4, 5, NOW() - INTERVAL '5 days'),
(2, 1, NOW() - INTERVAL '1 month'),
(3, 1, NOW() - INTERVAL '3 weeks'),
(1, 3, NOW() - INTERVAL '2 weeks'),
(5, 4, NOW() - INTERVAL '6 days'),
(7, 6, NOW() - INTERVAL '2 days'),
(9, 8, NOW() - INTERVAL '1 day'),
(1, 5, NOW() - INTERVAL '1 hour');



INSERT INTO likes (user_id, post_id, like_created_at) VALUES
(2, 1, NOW() - INTERVAL '29 days'),
(3, 1, NOW() - INTERVAL '28 days'),
(4, 1, NOW() - INTERVAL '25 days'),
(1, 2, NOW() - INTERVAL '20 days'),
(4, 2, NOW() - INTERVAL '19 days'),
(1, 3, NOW() - INTERVAL '13 days'),
(6, 5, NOW() - INTERVAL '3 days'),
(2, 6, NOW() - INTERVAL '1 day'),
(3, 6, NOW() - INTERVAL '12 hours'),
(4, 9, NOW() - INTERVAL '30 minutes');

--3

INSERT INTO users(user_name, Age) VALUES ('Vovan', 43);
INSERT INTO blogs(blog_name, user_id) VALUES ('Db', 11);
INSERT INTO posts(post_text, blog_id) VALUES ('Coo course', 11);


UPDATE posts
SET post_text = 'Cool course'
WHERE post_id = 11;


DELETE FROM subscriptions
WHERE blog_id NOT IN (SELECT blog_id FROM posts);

DELETE FROM blogs
WHERE blog_id NOT IN (SELECT blog_id FROM posts);

--4

SELECT MIN(age), MAX(age), AVG(age)
FROM users;


SELECT blog_id, COUNT(*) as post_count
FROM posts
GROUP BY blog_id
ORDER BY post_count DESC;


SELECT post_id, COUNT(*) AS like_count
FROM likes
GROUP BY post_id
HAVING COUNT(*) > 1
ORDER BY like_count DESC;


--5

SELECT
    b.blog_name,
    COUNT(p.post_id) AS total_posts,
    MIN(p.post_created_at) AS first_post_date,
    MAX(p.post_created_at) AS last_post_date
FROM blogs b
JOIN posts p ON b.blog_id = p.blog_id
GROUP BY b.blog_id, b.blog_name;


SELECT
    p.post_text,
    p.post_created_at,
    b.blog_name,
    u.user_name
FROM posts p
JOIN blogs b ON p.blog_id = b.blog_id
JOIN users u ON b.user_id = u.user_id
ORDER BY p.post_created_at DESC;


SELECT COUNT(*) AS without_blogs_count
FROM users u
LEFT JOIN blogs b ON u.user_id = b.user_id
WHERE blog_id IS NULL;


--6


CREATE OR REPLACE VIEW v_users_activity AS
SELECT
    u.user_id,
    u.user_name,
    u.user_created_at,
    COUNT(b.blog_id) AS blogs_count
FROM users u
LEFT JOIN blogs b ON u.user_id = b.user_id
GROUP BY u.user_id, u.user_name, u.user_created_at
ORDER BY blogs_count DESC;

SELECT * FROM v_users_activity;

CREATE OR REPLACE VIEW v_posts_likes AS
SELECT
    p.post_id,
    p.post_text,
    b.blog_name,
    p.post_created_at,
    COUNT(l.user_id) AS likes_count
FROM posts p
JOIN blogs b ON p.blog_id = b.blog_id
LEFT JOIN likes l ON p.post_id = l.post_id
GROUP BY p.post_id, p.post_text, b.blog_name, p.post_created_at
ORDER BY likes_count DESC
LIMIT 5;

SELECT * FROM v_posts_likes;











