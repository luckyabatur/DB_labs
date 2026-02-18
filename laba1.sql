DROP TABLE IF EXISTS likes CASCADE;
DROP TABLE IF EXISTS subscriptions CASCADE;
DROP TABLE IF EXISTS comments CASCADE;
DROP TABLE IF EXISTS posts CASCADE;
DROP TABLE IF EXISTS blogs CASCADE;
DROP TABLE IF EXISTS users CASCADE;


CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    user_name varchar(64) NOT NULL,
    age INT CHECK (age >= 18),
    user_created_at TIMESTAMP DEFAULT now()
);


CREATE TABLE blogs (
    blog_id SERIAL PRIMARY KEY,
    blog_name varchar(32) NOT NULL,
    blog_created_at TIMESTAMP DEFAULT now(),
    user_id INT REFERENCES users(user_id)
);

CREATE TABLE posts (
    post_id SERIAL PRIMARY KEY,
    post_text TEXT NOT NULL,
    post_created_at TIMESTAMP DEFAULT now(),
    blog_id INT REFERENCES blogs(blog_id)
);

CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    comment_text TEXT NOT NULL,
    comment_created_at TIMESTAMP DEFAULT now(),
    user_id INT REFERENCES users(user_id),
    post_id INT REFERENCES posts(post_id)
);

CREATE TABLE subscriptions (
    user_id INT REFERENCES users(user_id),
    blog_id INT REFERENCES blogs(blog_id),
    subscription_created_at TIMESTAMP DEFAULT now(),
    PRIMARY KEY(user_id, blog_id)
);

CREATE TABLE likes (
    user_id INT REFERENCES users(user_id),
    post_id INT REFERENCES posts(post_id),
    like_created_at TIMESTAMP DEFAULT now(),
    PRIMARY KEY(user_id, post_id)
);

