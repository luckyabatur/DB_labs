
--2   !!!

CREATE OR REPLACE PROCEDURE subscribe_to_blog(p_subscriber_id INT, p_blog_id INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_blog_owner_id INT;
BEGIN
    SELECT user_id INTO v_blog_owner_id
    FROM blogs
    WHERE blog_id = p_blog_id;

    IF v_blog_owner_id IS NULL THEN
        RAISE EXCEPTION 'блог с ID % не найден', p_blog_id;
    END IF;

    IF v_blog_owner_id = p_subscriber_id THEN
        RAISE EXCEPTION 'нельзя подписаться на себя! (User ID: %)', p_subscriber_id;
    END IF;

    INSERT INTO subscriptions (user_id, blog_id)
    VALUES (p_subscriber_id, p_blog_id);
END;
$$;


CREATE OR REPLACE FUNCTION get_user_activity_score(p_user_id INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_posts_count INT;
    v_comments_count INT;
    v_likes_given_count INT;
    v_total_score INT;
BEGIN
    SELECT COUNT(*) INTO v_posts_count FROM posts WHERE blog_id IN (SELECT blog_id FROM blogs WHERE user_id = p_user_id);
    SELECT COUNT(*) INTO v_comments_count FROM comments WHERE user_id = p_user_id;
    SELECT COUNT(*) INTO v_likes_given_count FROM likes WHERE user_id = p_user_id;

    v_total_score := (v_posts_count * 10) + (v_comments_count * 2) + (v_likes_given_count * 1);

    RETURN v_total_score;
END;
$$;


CREATE OR REPLACE FUNCTION get_post_preview(
    p_post_id INT,
    OUT out_author_name VARCHAR,
    OUT out_blog_name VARCHAR,
    OUT out_short_text TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT
        u.user_name,
        b.blog_name,
        LEFT(p.post_text, 20) || '...'
    INTO
        out_author_name,
        out_blog_name,
        out_short_text
    FROM posts p
    JOIN blogs b ON p.blog_id = b.blog_id
    JOIN users u ON b.user_id = u.user_id
    WHERE p.post_id = p_post_id;
END;
$$;

--3   !!!


DROP TABLE IF EXISTS deleted_posts_log;


CREATE TABLE deleted_posts_log (
    log_id SERIAL PRIMARY KEY,
    post_id INT,
    post_text TEXT,
    original_author_id INT,
    deleted_at TIMESTAMP DEFAULT now()
);

SELECT FROM deleted_posts_log;

CREATE OR REPLACE FUNCTION check_post_date_protection()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.post_created_at != OLD.post_created_at THEN
        RAISE EXCEPTION 'Запрещено изменять дату создания поста! Было: %, Стало: %', OLD.post_created_at, NEW.post_created_at;
    END IF;
    RETURN NEW;
END;
$$;


CREATE TRIGGER trg_protect_post_date
BEFORE UPDATE ON posts
FOR EACH ROW
EXECUTE FUNCTION check_post_date_protection();


CREATE OR REPLACE FUNCTION log_post_deletion()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO deleted_posts_log (post_id, post_text, original_author_id)
    VALUES (OLD.post_id, OLD.post_text, (SELECT user_id FROM blogs WHERE blog_id = OLD.blog_id));
    RETURN OLD;
END;
$$;


CREATE TRIGGER trg_audit_deleted_posts
AFTER DELETE ON posts
FOR EACH ROW
EXECUTE FUNCTION log_post_deletion();


--4   !!!

CREATE OR REPLACE PROCEDURE safe_subscribe(p_user_id INT, p_blog_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO subscriptions (user_id, blog_id)
    VALUES (p_user_id, p_blog_id);

EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'Ошибка: Пользователь % уже подписан на этот блог. Повторная подписка не требуется.', p_user_id;
    WHEN foreign_key_violation THEN
        RAISE WARNING 'Ошибка: Неверный id пользователя или блога. Проверьте данные.';
END;
$$;


-- 5   !!!

-- 1 процедурки

SELECT get_user_activity_score(2) AS user_2_score;

SELECT * FROM get_post_preview(1);

CALL safe_subscribe(1, 2);

--ошибка
CALL safe_subscribe(1, 9999);


-- тригеры
UPDATE posts SET post_text = 'ыаыа' WHERE post_id = 3;

--предупреждение
UPDATE posts SET post_created_at = '2000-01-01' WHERE post_id = 3;


--второй тригер
DELETE FROM comments WHERE post_id = 3;
DELETE FROM likes WHERE post_id = 3;

DELETE FROM posts WHERE post_id = 3;

SELECT * FROM posts WHERE post_id = 3;

SELECT * FROM deleted_posts_log ORDER BY log_id DESC;


