USE campus_phase4;
-- Run blocks individually; some statements deliberately raise errors.

SELECT VERSION() AS server_version;
 SHOW TABLES;
 SELECT ROUTINE_NAME,ROUTINE_TYPE FROM information_schema.ROUTINES
  WHERE ROUTINE_SCHEMA=DATABASE() ORDER BY ROUTINE_TYPE,ROUTINE_NAME;
 SELECT TRIGGER_NAME,ACTION_TIMING,EVENT_MANIPULATION FROM information_schema.TRIGGERS
  WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME;
 SELECT activity_id,title,status,capacity FROM ACTIVITY ORDER BY activity_id;
 SELECT enrollment_id,student_id,activity_id,enrollment_status FROM ENROLLMENT
  ORDER BY enrollment_id;

-- Program 1
CALL sp_activity_capacity_report(@rows);
  SELECT @rows AS processed_activities;

-- Program 2
CALL sp_feedback_report(1,@rows);
  SELECT @rows AS processed_activities;
  CALL sp_feedback_report(0,@rows);
  SELECT @rows AS result_code;

-- Program 3
SELECT enrollment_id,student_id,enrollment_status FROM ENROLLMENT
   WHERE activity_id=603 ORDER BY enrollment_id;
  CALL sp_register_student(705,102,603,'Individual',@msg);
  SELECT @msg AS message;
  CALL sp_register_student(706,103,603,'Individual',@msg);
  SELECT @msg AS message;
  CALL sp_register_student(707,102,603,'Individual',@msg);
  SELECT @msg AS message;
  CALL sp_register_student(708,104,601,'Individual',@msg);
  SELECT @msg AS message;
  SELECT enrollment_id,student_id,enrollment_status FROM ENROLLMENT
   WHERE activity_id=603 ORDER BY enrollment_id;

-- Program 4
SELECT activity_id,status FROM ACTIVITY WHERE activity_id=604;
  CALL sp_publish_activity(604,@msg);
  SELECT @msg AS message;
  INSERT INTO ACTIVITY_SESSION VALUES
   (604,1,'Design Basics','2026-12-21','10:00:00','12:00:00','Practical',501);
  CALL sp_publish_activity(604,@msg);
  SELECT @msg AS message;
  CALL sp_publish_activity(604,@msg);
  SELECT @msg AS message;
  SELECT activity_id,status FROM ACTIVITY WHERE activity_id=604;

-- Program 5
SELECT activity_id,title,fn_activity_duration(start_time,end_time)
   AS duration_minutes FROM ACTIVITY ORDER BY activity_id;
  SELECT fn_activity_duration('12:00:00','10:00:00');

-- Program 6
SELECT activity_id,title,fn_available_seats(activity_id) AS available
   FROM ACTIVITY ORDER BY activity_id;
  SELECT fn_available_seats(999);

-- Program 7
INSERT INTO FEEDBACK (feedback_id,enrollment_id,rating,comments)
   VALUES(1004,701,4,'Helpful exercises');
  INSERT INTO FEEDBACK (feedback_id,enrollment_id,rating,comments)
   VALUES(1005,704,5,'Too early');
  INSERT INTO FEEDBACK (feedback_id,enrollment_id,rating,comments)
   VALUES(1006,701,6,'Invalid rating');
  SELECT feedback_id,enrollment_id,rating,comments FROM FEEDBACK
   WHERE feedback_id>=1004 ORDER BY feedback_id;

-- Program 8
SELECT activity_id,status FROM ACTIVITY WHERE activity_id=603;
  UPDATE ACTIVITY SET status='Ongoing' WHERE activity_id=603;
  UPDATE ACTIVITY SET status='Completed' WHERE activity_id=603;
  UPDATE ACTIVITY SET title=title WHERE activity_id=603;
  UPDATE ACTIVITY SET status='Unknown' WHERE activity_id=603;
  SELECT activity_id,old_status,new_status,changed_at,changed_by
   FROM ACTIVITY_STATUS_AUDIT ORDER BY audit_id;

SELECT VERSION() AS server_version;
 SHOW TABLES;
 SELECT ROUTINE_NAME,ROUTINE_TYPE FROM information_schema.ROUTINES
  WHERE ROUTINE_SCHEMA=DATABASE() ORDER BY ROUTINE_TYPE,ROUTINE_NAME;
 SELECT TRIGGER_NAME,ACTION_TIMING,EVENT_MANIPULATION FROM information_schema.TRIGGERS
  WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME;
 SELECT activity_id,title,status,capacity FROM ACTIVITY ORDER BY activity_id;
 SELECT enrollment_id,student_id,activity_id,enrollment_status FROM ENROLLMENT
  ORDER BY enrollment_id;
