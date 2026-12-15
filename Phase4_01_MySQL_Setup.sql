CREATE DATABASE campus_phase4;
USE campus_phase4;

CREATE TABLE STUDENT (
     student_id INT NOT NULL,
     name VARCHAR(100) NOT NULL,
     email VARCHAR(120) NOT NULL UNIQUE,
     phone VARCHAR(20),
     department VARCHAR(60),
     year INT CHECK (year > 0),
     status VARCHAR(20) NOT NULL DEFAULT 'Active',
     PRIMARY KEY (student_id)
 ) ENGINE=InnoDB;

CREATE TABLE STAFF (
     staff_id INT NOT NULL,
     name VARCHAR(100) NOT NULL,
     email VARCHAR(120) NOT NULL UNIQUE,
     phone VARCHAR(20),
     department VARCHAR(60),
     designation VARCHAR(60),
     status VARCHAR(20) NOT NULL DEFAULT 'Active',
     PRIMARY KEY (staff_id)
 ) ENGINE=InnoDB;

CREATE TABLE CLUB (
     club_id INT NOT NULL,
     club_name VARCHAR(80) NOT NULL UNIQUE,
     description VARCHAR(200),
     department VARCHAR(60),
     status VARCHAR(20) NOT NULL DEFAULT 'Active',
     PRIMARY KEY (club_id)
 ) ENGINE=InnoDB;

CREATE TABLE ACTIVITY_CATEGORY (
     category_id INT NOT NULL,
     category_name VARCHAR(80) NOT NULL UNIQUE,
     description VARCHAR(200),
     PRIMARY KEY (category_id)
 ) ENGINE=InnoDB;

CREATE TABLE VENUE (
     venue_id INT NOT NULL,
     venue_name VARCHAR(80) NOT NULL,
     building VARCHAR(80),
     floor VARCHAR(20),
     room VARCHAR(20),
     capacity INT NOT NULL CHECK (capacity > 0),
     venue_type VARCHAR(40),
     status VARCHAR(20) NOT NULL DEFAULT 'Active',
     PRIMARY KEY (venue_id)
 ) ENGINE=InnoDB;

CREATE TABLE ACTIVITY (
     activity_id INT NOT NULL,
     title VARCHAR(100) NOT NULL,
     description VARCHAR(200),
     activity_date DATE NOT NULL,
     start_time TIME NOT NULL,
     end_time TIME NOT NULL,
     capacity INT NOT NULL CHECK (capacity > 0),
     status VARCHAR(20) NOT NULL DEFAULT 'Draft' CHECK (status IN ('Draft','Open','Ongoing','Completed',
 'Cancelled')),
     category_id INT NOT NULL,
     primary_club_id INT,
     PRIMARY KEY (activity_id),
     FOREIGN KEY (category_id) REFERENCES ACTIVITY_CATEGORY(category_id),
     FOREIGN KEY (primary_club_id) REFERENCES CLUB(club_id),
     CHECK (end_time > start_time)
 ) ENGINE=InnoDB;

CREATE TABLE ACTIVITY_TAG (
     activity_id INT NOT NULL,
     tag VARCHAR(60) NOT NULL,
     PRIMARY KEY (activity_id, tag),
     FOREIGN KEY (activity_id) REFERENCES ACTIVITY(activity_id)
 ) ENGINE=InnoDB;

CREATE TABLE ACTIVITY_SESSION (
     activity_id INT NOT NULL,
     session_no INT CHECK (session_no > 0) NOT NULL,
     session_title VARCHAR(100) NOT NULL,
     session_date DATE NOT NULL,
     start_time TIME NOT NULL,
     end_time TIME NOT NULL,
     session_type VARCHAR(40),
     venue_id INT NOT NULL,
     PRIMARY KEY (activity_id, session_no),
     FOREIGN KEY (activity_id) REFERENCES ACTIVITY(activity_id),
     FOREIGN KEY (venue_id) REFERENCES VENUE(venue_id),
     CHECK (end_time > start_time)
 ) ENGINE=InnoDB;

CREATE TABLE ENROLLMENT (
     enrollment_id INT NOT NULL,
     student_id INT NOT NULL,
     activity_id INT NOT NULL,
     registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     enrollment_status VARCHAR(20) NOT NULL DEFAULT 'Registered' CHECK (enrollment_status IN (
 'Registered','Waitlisted','Cancelled','Attended')),
     participation_type VARCHAR(30) NOT NULL,
     PRIMARY KEY (enrollment_id),
     FOREIGN KEY (student_id) REFERENCES STUDENT(student_id),
     FOREIGN KEY (activity_id) REFERENCES ACTIVITY(activity_id)
 ) ENGINE=InnoDB;

CREATE TABLE ATTENDANCE (
     attendance_id INT NOT NULL,
     enrollment_id INT NOT NULL UNIQUE,
     check_in_time TIMESTAMP NULL DEFAULT NULL,
     attendance_status VARCHAR(20) NOT NULL,
     PRIMARY KEY (attendance_id),
     FOREIGN KEY (enrollment_id) REFERENCES ENROLLMENT(enrollment_id)
 ) ENGINE=InnoDB;

CREATE TABLE RESULT (
     result_id INT NOT NULL,
     enrollment_id INT NOT NULL,
     score DECIMAL(8,2),
     `rank` INT CHECK (`rank` > 0),
     result_status VARCHAR(30) NOT NULL,
     published_at TIMESTAMP NULL DEFAULT NULL,
     PRIMARY KEY (result_id),
     FOREIGN KEY (enrollment_id) REFERENCES ENROLLMENT(enrollment_id)
 ) ENGINE=InnoDB;

CREATE TABLE FEEDBACK (
     feedback_id INT NOT NULL,
     enrollment_id INT NOT NULL,
     rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
     comments VARCHAR(300),
     submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     PRIMARY KEY (feedback_id),
     FOREIGN KEY (enrollment_id) REFERENCES ENROLLMENT(enrollment_id)
 ) ENGINE=InnoDB;

CREATE TABLE CLUB_MEMBERSHIP (
     student_id INT NOT NULL,
     club_id INT NOT NULL,
     joined_on DATE NOT NULL,
     member_role VARCHAR(40),
     membership_status VARCHAR(20) NOT NULL DEFAULT 'Active',
     PRIMARY KEY (student_id, club_id),
     FOREIGN KEY (student_id) REFERENCES STUDENT(student_id),
     FOREIGN KEY (club_id) REFERENCES CLUB(club_id)
 ) ENGINE=InnoDB;

CREATE TABLE COORDINATOR_ASSIGNMENT (
     assignment_id INT NOT NULL,
     staff_id INT NOT NULL,
     activity_id INT NOT NULL,
     assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     role VARCHAR(40),
     assignment_status VARCHAR(20) NOT NULL,
     PRIMARY KEY (assignment_id),
     FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id),
     FOREIGN KEY (activity_id) REFERENCES ACTIVITY(activity_id)
 ) ENGINE=InnoDB;

INSERT INTO STUDENT (student_id, name, email, phone, department, year, status) VALUES
     (101, 'Aman Singh', 'aman@example.com', '9000000001', 'CSE', 2, 'Active'),
     (102, 'Meera Kaur', 'meera@example.com', '9000000002', 'ECE', 2, 'Active');

INSERT INTO STAFF (staff_id, name, email, phone, department, designation, status) VALUES
     (201, 'Ravi Sharma', 'ravi@example.com', '9000000003', 'CSE', 'Professor', 'Active'),
     (202, 'Neha Verma', 'neha@example.com', '9000000004', 'ECE', 'Lecturer', 'Active');

INSERT INTO CLUB (club_id, club_name, description, department, status) VALUES
     (301, 'Coding Club', 'Programming activities', 'CSE', 'Active'),
     (302, 'Robotics Club', 'Robotics projects', 'ECE', 'Active');

INSERT INTO ACTIVITY_CATEGORY (category_id, category_name, description) VALUES
     (401, 'Workshop', 'Skill development'),
     (402, 'Contest', 'Competitive activities');

INSERT INTO VENUE (venue_id, venue_name, building, floor, room, capacity, venue_type, status) VALUES
     (501, 'Lab A', 'Block A', '1', '101', 60, 'Lab', 'Active'),
     (502, 'Hall B', 'Block B', '0', 'G01', 100, 'Hall', 'Active');

INSERT INTO ACTIVITY (activity_id, title, description, activity_date, start_time, end_time, capacity,
 status, category_id, primary_club_id) VALUES
     (601, 'Python Workshop', 'Python fundamentals', '2026-11-20', '09:00:00', '11:00:00', 40,
 'Completed', 401, 301),
     (602, 'Coding Contest', 'Algorithm challenge', '2026-11-21', '10:00:00', '12:00:00', 50,
 'Completed', 402, 302);

INSERT INTO ACTIVITY_TAG (activity_id, tag) VALUES
     (601, 'Python'),
     (601, 'Beginner'),
     (602, 'Algorithms'),
     (602, 'Coding');

INSERT INTO ACTIVITY_SESSION (activity_id, session_no, session_title, session_date, start_time,
 end_time, session_type, venue_id) VALUES
     (601, 1, 'Introduction', '2026-11-20', '09:00:00', '10:00:00', 'Lecture', 501),
     (601, 2, 'Practice', '2026-11-20', '10:00:00', '11:00:00', 'Practical', 501),
     (602, 1, 'Final round', '2026-11-21', '10:00:00', '12:00:00', 'Round', 502);

INSERT INTO ENROLLMENT (enrollment_id, student_id, activity_id, registered_at, enrollment_status,
 participation_type) VALUES
     (701, 101, 601, '2026-11-18 10:00:00', 'Attended', 'Individual'),
     (702, 102, 602, '2026-11-18 11:00:00', 'Attended', 'Individual'),
     (703, 101, 602, '2026-11-18 12:00:00', 'Attended', 'Individual');

INSERT INTO ATTENDANCE (attendance_id, enrollment_id, check_in_time, attendance_status) VALUES
     (801, 701, '2026-11-20 08:55:00', 'Present'),
     (802, 702, '2026-11-21 09:55:00', 'Present'),
     (803, 703, '2026-11-21 09:56:00', 'Present');

INSERT INTO RESULT (result_id, enrollment_id, score, `rank`, result_status, published_at) VALUES
     (901, 702, 95, 1, 'Published', '2026-11-21 13:00:00'),
     (902, 703, 88, 2, 'Published', '2026-11-21 13:00:00');

INSERT INTO FEEDBACK (feedback_id, enrollment_id, rating, comments, submitted_at) VALUES
     (1001, 701, 5, 'Useful workshop', '2026-11-20 11:30:00'),
     (1002, 702, 4, 'Good contest', '2026-11-21 12:30:00'),
     (1003, 703, 5, 'Great challenge', '2026-11-21 12:35:00');

INSERT INTO CLUB_MEMBERSHIP (student_id, club_id, joined_on, member_role, membership_status) VALUES
     (101, 301, '2026-08-01', 'Member', 'Active'),
     (102, 302, '2026-08-02', 'Member', 'Active'),
     (101, 302, '2026-08-03', 'Member', 'Active');

INSERT INTO COORDINATOR_ASSIGNMENT (assignment_id, staff_id, activity_id, assigned_at, role,
 assignment_status) VALUES
     (1101, 201, 601, '2026-11-15 10:00:00', 'Lead', 'Assigned'),
     (1102, 202, 602, '2026-11-15 11:00:00', 'Lead', 'Assigned');

-- Reconstructed fixtures: exact unspecified names and dates are not in the report.
INSERT INTO STUDENT (student_id,name,email,status) VALUES
(103,'Test Student 103','student103@example.com','Active'),
(104,'Test Student 104','student104@example.com','Active');
INSERT INTO ACTIVITY (activity_id,title,activity_date,start_time,end_time,capacity,status,category_id) VALUES
(603,'Web Workshop','2026-12-20','10:00:00','12:00:00',2,'Open',401),
(604,'Design Workshop','2026-12-21','10:00:00','12:00:00',10,'Draft',401);
INSERT INTO ACTIVITY_SESSION VALUES (603,1,'Web Basics','2026-12-20','10:00:00','12:00:00','Practical',501);
INSERT INTO ENROLLMENT (enrollment_id,student_id,activity_id,registered_at,enrollment_status,participation_type) VALUES (704,101,603,'2026-12-19 10:00:00','Registered','Individual');
