CREATE DATABASE IF NOT EXISTS online_exam CHARACTER SET utf8mb4;
USE online_exam;

CREATE TABLE IF NOT EXISTS admins(
 id INT AUTO_INCREMENT PRIMARY KEY,
 username VARCHAR(60) UNIQUE NOT NULL,
 password_hash CHAR(64) NOT NULL
);
CREATE TABLE IF NOT EXISTS students(
 id INT AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(100) NOT NULL,
 email VARCHAR(150) UNIQUE NOT NULL,
 password_hash CHAR(64) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS questions(
 id INT AUTO_INCREMENT PRIMARY KEY,
 subject VARCHAR(100) NOT NULL DEFAULT 'General',
 question_text VARCHAR(600) NOT NULL,
 option_a VARCHAR(250) NOT NULL,
 option_b VARCHAR(250) NOT NULL,
 option_c VARCHAR(250) NOT NULL,
 option_d VARCHAR(250) NOT NULL,
 correct_option CHAR(1) NOT NULL
);
CREATE TABLE IF NOT EXISTS results(
 id INT AUTO_INCREMENT PRIMARY KEY,
 student_id INT NOT NULL,
 score INT NOT NULL,
 total_questions INT NOT NULL,
 percentage DECIMAL(5,2) NOT NULL,
 subject VARCHAR(100) NOT NULL DEFAULT 'General',
 taken_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE
);

SET @add_question_subject = IF(
 (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='questions' AND COLUMN_NAME='subject')=0,
 'ALTER TABLE questions ADD COLUMN subject VARCHAR(100) NOT NULL DEFAULT ''General''',
 'SELECT 1'
);
PREPARE add_question_subject_stmt FROM @add_question_subject;
EXECUTE add_question_subject_stmt;
DEALLOCATE PREPARE add_question_subject_stmt;

SET @add_result_subject = IF(
 (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='results' AND COLUMN_NAME='subject')=0,
 'ALTER TABLE results ADD COLUMN subject VARCHAR(100) NOT NULL DEFAULT ''General''',
 'SELECT 1'
);
PREPARE add_result_subject_stmt FROM @add_result_subject;
EXECUTE add_result_subject_stmt;
DEALLOCATE PREPARE add_result_subject_stmt;

INSERT IGNORE INTO admins(username,password_hash) VALUES('admin',SHA2('admin123',256));

INSERT INTO questions(subject,question_text,option_a,option_b,option_c,option_d,correct_option)
SELECT seed.subject,seed.question_text,seed.option_a,seed.option_b,seed.option_c,seed.option_d,seed.correct_option
FROM (
 SELECT 'Physics' subject,'What is the SI unit of electric current?' question_text,'Volt' option_a,'Ampere' option_b,'Ohm' option_c,'Watt' option_d,'B' correct_option
 UNION ALL SELECT 'Physics','What force causes objects to fall toward Earth?','Magnetic force','Friction','Gravity','Buoyant force','C'
 UNION ALL SELECT 'Physics','Which law states that force equals mass times acceleration?','Newton''s first law','Newton''s second law','Newton''s third law','The law of gravitation','B'
 UNION ALL SELECT 'Physics','Which type of wave can travel through a vacuum?','Sound wave','Water wave','Light wave','Seismic wave','C'
 UNION ALL SELECT 'Physics','What is the approximate speed of light in a vacuum?','300,000 km/s','30,000 km/s','3,000 km/s','300 km/s','A'
 UNION ALL SELECT 'Chemistry','What is the chemical formula for water?','CO2','H2O','O2','NaCl','B'
 UNION ALL SELECT 'Chemistry','What is the atomic number of carbon?','4','6','8','12','B'
 UNION ALL SELECT 'Chemistry','A solution with a pH of 7 is considered what?','Acidic','Basic','Neutral','Radioactive','C'
 UNION ALL SELECT 'Chemistry','Which gas makes up most of Earth''s atmosphere?','Oxygen','Carbon dioxide','Nitrogen','Hydrogen','C'
 UNION ALL SELECT 'Chemistry','What is the smallest unit of an element that retains its properties?','Cell','Atom','Compound','Mixture','B'
 UNION ALL SELECT 'Mathematics','What is 12 multiplied by 8?','86','92','96','108','C'
 UNION ALL SELECT 'Mathematics','What is the sum of the interior angles of a triangle?','90 degrees','180 degrees','270 degrees','360 degrees','B'
 UNION ALL SELECT 'Mathematics','What is the square root of 81?','7','8','9','10','C'
 UNION ALL SELECT 'Mathematics','Solve for x: 2x + 3 = 11.','3','4','5','7','B'
 UNION ALL SELECT 'Mathematics','What is the value of pi rounded to two decimal places?','3.14','3.41','2.14','4.13','A'
 UNION ALL SELECT 'Biology','Which part of the cell is often called its powerhouse?','Nucleus','Mitochondrion','Ribosome','Cell wall','B'
 UNION ALL SELECT 'Biology','Which molecule carries genetic information in most living things?','DNA','Starch','Glucose','Hemoglobin','A'
 UNION ALL SELECT 'Biology','What is the process by which plants make food using sunlight?','Respiration','Fermentation','Photosynthesis','Digestion','C'
 UNION ALL SELECT 'Biology','Which blood cells help carry oxygen around the body?','Red blood cells','White blood cells','Platelets','Nerve cells','A'
 UNION ALL SELECT 'Biology','What is the basic structural unit of life?','Atom','Organ','Cell','Tissue','C'
 UNION ALL SELECT 'Computer Science','Which component executes program instructions?','CPU','Monitor','Keyboard','Printer','A'
 UNION ALL SELECT 'Computer Science','What does HTML primarily define in a web page?','Its structure and content','Its network address','Its database tables','Its operating system','A'
 UNION ALL SELECT 'Computer Science','Which language is commonly used to style web pages?','SQL','CSS','Bash','XML','B'
 UNION ALL SELECT 'Computer Science','Which SQL command retrieves data from a table?','SELECT','DELETE','UPDATE','DROP','A'
 UNION ALL SELECT 'Computer Science','Which Java keyword is used to declare a class?','method','class','object','define','B'
 UNION ALL SELECT 'General','How many days are there in a leap year?','364','365','366','367','C'
 UNION ALL SELECT 'General','Which is the largest ocean on Earth?','Atlantic Ocean','Indian Ocean','Arctic Ocean','Pacific Ocean','D'
 UNION ALL SELECT 'General','What is the capital city of France?','Rome','Paris','Madrid','Lisbon','B'
 UNION ALL SELECT 'General','How many sides does a hexagon have?','Five','Six','Seven','Eight','B'
 UNION ALL SELECT 'General','How many metres are in one kilometre?','100','500','1,000','10,000','C'
) AS seed
WHERE NOT EXISTS (
 SELECT 1 FROM questions existing
 WHERE existing.subject=seed.subject AND existing.question_text=seed.question_text
);
