USE campus_phase4;

CREATE TABLE ACTIVITY_STATUS_AUDIT (
   audit_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
   activity_id INT NOT NULL,
   old_status VARCHAR(20) NOT NULL,
   new_status VARCHAR(20) NOT NULL,
   changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
   changed_by VARCHAR(288) NOT NULL,
   FOREIGN KEY (activity_id) REFERENCES ACTIVITY(activity_id)
 ) ENGINE=InnoDB;

DELIMITER $$
CREATE PROCEDURE sp_activity_capacity_report(OUT p_rows INT)
 BEGIN
   DECLARE v_done INT DEFAULT 0;
   DECLARE v_id INT;
   DECLARE v_title VARCHAR(100);
   DECLARE v_capacity INT;
   DECLARE v_used INT;
   DECLARE v_msg TEXT;
   DECLARE cur_activity CURSOR FOR
     SELECT activity_id,title,capacity FROM ACTIVITY
     ORDER BY activity_id;
   DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
   DECLARE EXIT HANDLER FOR SQLEXCEPTION
   BEGIN
     GET DIAGNOSTICS CONDITION 1 v_msg=MESSAGE_TEXT;
     SET p_rows=-1;
     SELECT v_msg AS error_message;
   END;
   DROP TEMPORARY TABLE IF EXISTS tmp_capacity;
   CREATE TEMPORARY TABLE tmp_capacity (
     activity_id INT, title VARCHAR(100), capacity INT,
     occupied INT, remaining INT, seat_status VARCHAR(20));
   SET p_rows=0;
   OPEN cur_activity;
   read_loop: LOOP
     FETCH cur_activity INTO v_id,v_title,v_capacity;
     IF v_done=1 THEN LEAVE read_loop; END IF;
     SELECT COUNT(*) INTO v_used FROM ENROLLMENT
        WHERE activity_id=v_id
        AND enrollment_status IN ('Registered','Attended');
     INSERT INTO tmp_capacity VALUES
        (v_id,v_title,v_capacity,v_used,
         GREATEST(v_capacity-v_used,0),
         CASE WHEN v_used>v_capacity THEN 'Over capacity'
              WHEN v_used=v_capacity THEN 'Full'
              ELSE 'Seats available' END);
     SET p_rows=p_rows+1;
   END LOOP;
   CLOSE cur_activity;
   SELECT * FROM tmp_capacity ORDER BY activity_id;
 END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_feedback_report(IN p_min INT, OUT p_rows INT)
 BEGIN
   DECLARE v_done INT DEFAULT 0;
   DECLARE v_id INT;
   DECLARE v_title VARCHAR(100);
   DECLARE v_count INT;
   DECLARE v_avg DECIMAL(4,2);
   DECLARE v_msg TEXT;
   DECLARE cur_feedback CURSOR FOR
     SELECT activity_id,title FROM ACTIVITY ORDER BY activity_id;
   DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
   DECLARE EXIT HANDLER FOR SQLEXCEPTION
   BEGIN
     GET DIAGNOSTICS CONDITION 1 v_msg=MESSAGE_TEXT;
     SET p_rows=-1;
     SELECT v_msg AS error_message;
   END;
   IF p_min IS NULL OR p_min<1 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Minimum must be positive';
   END IF;
   DROP TEMPORARY TABLE IF EXISTS tmp_feedback;
   CREATE TEMPORARY TABLE tmp_feedback (
     activity_id INT,title VARCHAR(100),responses INT,
     average_rating DECIMAL(4,2),review_label VARCHAR(25));
   SET p_rows=0;
   OPEN cur_feedback;
   read_loop: LOOP
     FETCH cur_feedback INTO v_id,v_title;
     IF v_done=1 THEN LEAVE read_loop; END IF;
     SELECT COUNT(*),AVG(f.rating) INTO v_count,v_avg
        FROM FEEDBACK f JOIN ENROLLMENT e
        ON e.enrollment_id=f.enrollment_id
        WHERE e.activity_id=v_id;
     INSERT INTO tmp_feedback VALUES (v_id,v_title,v_count,v_avg,
        CASE WHEN v_count<p_min THEN 'Insufficient responses'
             WHEN v_avg>=4 THEN 'High satisfaction'
             ELSE 'Review needed' END);
     SET p_rows=p_rows+1;
   END LOOP;
   CLOSE cur_feedback;
   SELECT * FROM tmp_feedback ORDER BY activity_id;
 END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_register_student(
   IN p_id INT, IN p_student INT, IN p_activity INT,
   IN p_type VARCHAR(30), OUT p_message VARCHAR(255))
 BEGIN
   DECLARE v_status VARCHAR(20);
   DECLARE v_capacity INT;
   DECLARE v_used INT;
   DECLARE v_exists INT;
   DECLARE v_new VARCHAR(20);
   DECLARE v_missing INT DEFAULT 0;
   DECLARE v_msg TEXT;
   DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
   DECLARE EXIT HANDLER FOR SQLEXCEPTION
   BEGIN
     ROLLBACK;
     GET DIAGNOSTICS CONDITION 1 v_msg=MESSAGE_TEXT;
     SET p_message=CONCAT('FAILED: ',v_msg);
   END;
   START TRANSACTION;
   IF p_id IS NULL OR p_id<=0 OR p_type IS NULL
       OR TRIM(p_type)='' THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid enrollment input';
   END IF;
   SELECT status,capacity INTO v_status,v_capacity
     FROM ACTIVITY WHERE activity_id=p_activity FOR UPDATE;
   IF v_missing=1 OR v_status<>'Open' THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Activity is missing or not open';
   END IF;
   SELECT COUNT(*) INTO v_exists FROM STUDENT
     WHERE student_id=p_student AND status='Active';
   IF v_exists=0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Active student required';
   END IF;
   SELECT COUNT(*) INTO v_exists FROM ENROLLMENT
     WHERE student_id=p_student AND activity_id=p_activity
        AND enrollment_status<>'Cancelled';
   IF v_exists>0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student already enrolled';
   END IF;
   SELECT COUNT(*) INTO v_used FROM ENROLLMENT
     WHERE activity_id=p_activity
        AND enrollment_status IN ('Registered','Attended');
   SET v_new=IF(v_used<v_capacity,'Registered','Waitlisted');
   INSERT INTO ENROLLMENT
     (enrollment_id,student_id,activity_id,enrollment_status,participation_type)
     VALUES(p_id,p_student,p_activity,v_new,p_type);
   COMMIT;
   SET p_message=CONCAT('OK: ',v_new);
 END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_publish_activity(IN p_activity INT,
   OUT p_message VARCHAR(255))
 BEGIN
   DECLARE v_status VARCHAR(20);
   DECLARE v_capacity INT;
   DECLARE v_count INT;
   DECLARE v_bad INT;
   DECLARE v_missing INT DEFAULT 0;
   DECLARE v_msg TEXT;
   DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
   DECLARE EXIT HANDLER FOR SQLEXCEPTION
   BEGIN
     ROLLBACK;
     GET DIAGNOSTICS CONDITION 1 v_msg=MESSAGE_TEXT;
     SET p_message=CONCAT('FAILED: ',v_msg);
   END;
   START TRANSACTION;
   SELECT status,capacity INTO v_status,v_capacity FROM ACTIVITY
     WHERE activity_id=p_activity FOR UPDATE;
   IF v_missing=1 OR v_status<>'Draft' THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Activity missing or not Draft';
   END IF;
   SELECT COUNT(*) INTO v_count FROM ACTIVITY_SESSION
     WHERE activity_id=p_activity;
   IF v_count=0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='At least one session required';
   END IF;
   SELECT COUNT(*) INTO v_bad FROM ACTIVITY_SESSION x
     JOIN VENUE v ON v.venue_id=x.venue_id
     WHERE x.activity_id=p_activity
        AND (v.capacity<v_capacity OR v.status<>'Active');
   IF v_bad>0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Venue inactive or too small';
   END IF;
   SELECT COUNT(*) INTO v_bad FROM ACTIVITY_SESSION x
     JOIN ACTIVITY_SESSION y ON x.venue_id=y.venue_id
        AND x.session_date=y.session_date
        AND x.start_time<y.end_time AND x.end_time>y.start_time
        AND (x.activity_id<>y.activity_id OR x.session_no<>y.session_no)
     WHERE x.activity_id=p_activity;
   IF v_bad>0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Venue schedule overlaps';
   END IF;
   UPDATE ACTIVITY SET status='Open' WHERE activity_id=p_activity;
   COMMIT;
   SET p_message='OK: Activity opened';
 END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_activity_duration(p_start TIME,p_end TIME)
  RETURNS DECIMAL(10,2)
  DETERMINISTIC NO SQL
  BEGIN
    IF p_start IS NULL OR p_end IS NULL OR p_end<=p_start
        OR p_start<'00:00:00' OR p_end>='24:00:00' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid same-day time range';
    END IF;
    RETURN ROUND(TIME_TO_SEC(TIMEDIFF(p_end,p_start))/60,2);
  END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_available_seats(p_activity INT)
 RETURNS INT
 NOT DETERMINISTIC READS SQL DATA
 BEGIN
   DECLARE v_capacity INT;
   DECLARE v_used INT;
   DECLARE v_missing INT DEFAULT 0;
   DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
   SELECT capacity INTO v_capacity FROM ACTIVITY
     WHERE activity_id=p_activity;
   IF v_missing=1 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Activity not found';
   END IF;
   SELECT COUNT(*) INTO v_used FROM ENROLLMENT
     WHERE activity_id=p_activity
       AND enrollment_status IN ('Registered','Attended');
   RETURN GREATEST(v_capacity-v_used,0);
 END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_feedback_validate BEFORE INSERT ON FEEDBACK
 FOR EACH ROW
 BEGIN
   DECLARE v_valid INT;
   IF NEW.rating IS NULL OR NEW.rating NOT BETWEEN 1 AND 5 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Rating must be 1 to 5';
   END IF;
   SELECT COUNT(*) INTO v_valid FROM ENROLLMENT e
     JOIN ACTIVITY a ON a.activity_id=e.activity_id
     JOIN ATTENDANCE t ON t.enrollment_id=e.enrollment_id
     WHERE e.enrollment_id=NEW.enrollment_id
       AND e.enrollment_status='Attended'
       AND t.attendance_status='Present' AND a.status='Completed';
   IF v_valid=0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Completed participation required';
   END IF;
 END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_activity_status_audit AFTER UPDATE ON ACTIVITY
  FOR EACH ROW
  BEGIN
    IF NEW.status IS NULL OR NEW.status NOT IN
        ('Draft','Open','Ongoing','Completed','Cancelled') THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid activity status';
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
      INSERT INTO ACTIVITY_STATUS_AUDIT
         (activity_id,old_status,new_status,changed_at,changed_by)
      VALUES(NEW.activity_id,OLD.status,NEW.status,NOW(),USER());
    END IF;
  END$$
DELIMITER ;
