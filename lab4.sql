-- 0
TRUNCATE TABLE likes, subscriptions, comments, posts, blogs, users RESTART IDENTITY CASCADE;

-- 1. Генерируем 100,000 пользователей
INSERT INTO users (user_name, age, user_created_at)
SELECT
    'User_' || i,
    (random() * 60 + 18)::int, -- возраст 18-78
    NOW() - (random() * interval '5 years')
FROM generate_series(1, 100000) AS i;

-- 2. Генерируем 50,000 блогов (у половины пользователей)
INSERT INTO blogs (blog_name, user_id, blog_created_at)
SELECT
    'Blog of ' || user_name,
    user_id,
    NOW() - (random() * interval '4 years')
FROM users
WHERE user_id <= 50000;

-- 3. Генерируем 200,000 постов (по 4 поста на блог)
INSERT INTO posts (post_text, blog_id, post_created_at)
SELECT
    md5(random()::text) || ' some text content ' || md5(i::text), -- Генерируем случайный текст
    (i % 50000) + 1, -- Привязываем к блогам циклично
    NOW() - (random() * interval '3 years')
FROM generate_series(1, 200000) AS i;


ANALYZE;

-- !!!!!!!!!!  1  !!!!!!!!!!!

-- 1.1
EXPLAIN ANALYZE
SELECT * FROM posts
WHERE post_created_at BETWEEN '2024-01-01' AND '2024-02-01';

CREATE INDEX idx_posts_created_at ON posts USING btree (post_created_at);

-- 1.2
EXPLAIN ANALYZE
SELECT * FROM posts
WHERE to_tsvector('english', post_text) @@ to_tsquery('content');

CREATE INDEX idx_posts_text_gin ON posts USING gin (to_tsvector('english', post_text));