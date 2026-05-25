CREATE DATABASE college_notice_board;
USE college_notice_board;

drop table users;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT not null,
    username VARCHAR(50) not null UNIQUE,
    user_password VARCHAR(50) not null,
    role VARCHAR(20) not null
);

drop table notices;
CREATE TABLE notices (
    notice_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) not null,
    content TEXT not null,
    created_by INT not null,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP not null,
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);


DELIMITER $$

CREATE PROCEDURE registeruser(
    IN p_username VARCHAR(30),
    IN p_userpassword VARCHAR(40),
    IN p_role VARCHAR(30)

)
BEGIN
    INSERT INTO users(username, user_password, role)
    VALUES(p_username, p_userpassword, p_role);
END $$

DELIMITER ;

CALL registeruser('teacher1', '1234', 'teacher');
select * from users;

DELIMITER $$

CREATE PROCEDURE userlogin(

    IN p_username VARCHAR(40),
    IN p_password VARCHAR(30)

)
BEGIN
    SELECT * FROM users
    WHERE username = p_username
    AND user_password = p_password;

END $$
DELIMITER ;
CALL userlogin('teacher1', '1234');

DELIMITER $$

CREATE PROCEDURE checkpermission(
    IN p_user_id INT
)

BEGIN
    DECLARE user_role VARCHAR(20);
    SELECT role INTO user_role
    FROM users
    WHERE user_id = p_user_id;
    IF user_role != 'teacher1' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Permission Denied';
    END IF;

END $$

DELIMITER ;

DELIMITER $$
CREATE PROCEDURE createnotice(

    IN p_user_id INT,
    IN p_title VARCHAR(100),
    IN p_content TEXT
)

BEGIN
    CALL checkpermission(p_user_id);
    INSERT INTO notices(title, content, created_by)
    VALUES(p_title, p_content, p_user_id);
END $$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE viewnotices()
BEGIN
    SELECT *
    FROM notices;
END $$

DELIMITER ;


