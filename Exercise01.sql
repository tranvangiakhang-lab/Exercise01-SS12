CREATE DATABASE social_network;
USE social_network;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE
);

CREATE TABLE likes_table (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE
);

CREATE TABLE follows (
    follow_id INT AUTO_INCREMENT PRIMARY KEY,
    follower_id INT NOT NULL,
    following_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (follower_id) REFERENCES users(user_id)
    ON DELETE CASCADE,
    FOREIGN KEY (following_id) REFERENCES users(user_id)
    ON DELETE CASCADE
);


INSERT INTO users(username, email, password)
VALUES
('khang', 'khang@gmail.com', '123456'),
('an', 'an@gmail.com', '123456'),
('minh', 'minh@gmail.com', '123456'),
('linh', 'linh@gmail.com', '123456'),
('tuan', 'tuan@gmail.com', '123456');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Hello everyone'),
(2, 'My first post'),
(3, 'Learning MySQL'),
(1, 'Social Network Project'),
(4, 'Good morning');

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Nice post'),
(1, 3, 'Very good'),
(2, 1, 'Welcome'),
(3, 4, 'Great job'),
(4, 5, 'Interesting');

INSERT INTO likes_table(post_id, user_id)
VALUES
(1,1),
(1,2),
(1,3),
(2,1),
(2,4),
(3,5),
(4,2);

INSERT INTO follows(follower_id, following_id)
VALUES
(1,2),
(1,3),
(2,1),
(3,4),
(5,1);


CREATE VIEW view_user_info AS
SELECT
    user_id,
    username,
    email,
    created_at
FROM users;

SELECT * FROM view_user_info;


CREATE VIEW view_post_statistics AS
SELECT
    p.post_id,
    p.content,
    u.username,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
LEFT JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes_table l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY p.post_id, p.content, u.username;

SELECT * FROM view_post_statistics;


DELIMITER $$

CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF p_email NOT LIKE '%@%' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email khong hop le';
    ELSE
        INSERT INTO users(username, password, email)
        VALUES(p_username, p_password, p_email);
    END IF;
END $$

DELIMITER ;

CALL sp_add_user('hoa', '123456', 'hoa@gmail.com');


DELIMITER $$

CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES(p_user_id, p_content);

    SET p_new_post_id = LAST_INSERT_ID();
END $$

DELIMITER ;

SET @new_id = 0;
CALL sp_create_post(1, 'New post from procedure', @new_id);
SELECT @new_id;


DELIMITER $$

CREATE PROCEDURE sp_get_friends_posts(
    IN p_user_id INT,
    IN p_limit_val INT,
    IN p_offset_val INT
)
BEGIN
    SELECT
        p.post_id,
        u.username,
        p.content,
        p.created_at
    FROM posts p
    JOIN users u ON p.user_id = u.user_id
    WHERE p.user_id IN (
        SELECT following_id
        FROM follows
        WHERE follower_id = p_user_id
    )
    AND p.is_deleted = FALSE
    ORDER BY p.created_at DESC
    LIMIT p_limit_val OFFSET p_offset_val;
END $$

DELIMITER ;

CALL sp_get_friends_posts(1, 10, 0);

DELETE FROM users
WHERE user_id = 2;


UPDATE posts
SET is_deleted = TRUE
WHERE post_id = 1;

SELECT * FROM view_post_statistics;


