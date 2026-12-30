SET SERVEROUTPUT ON SIZE UNLIMITED;

BEGIN
    sp_allocate_flight(
        p_flight_id  => 'FL-106',
        p_gate_id    => 'G-T1-C1',
        p_start_time => TO_TIMESTAMP('2026-10-15 11:30:00', 'YYYY-MM-DD HH24:MI:SS'),
        p_end_time   => TO_TIMESTAMP('2026-10-15 13:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        p_buffer_min => 15
    );
END;
/

BEGIN
    INSERT INTO flights VALUES (
        'FL-TEST1', 'EK999', 'AL-EK', 'Boeing 737', 'Medium', 'Departure',
        'DXB', 'MUC', NULL, TO_TIMESTAMP('2026-10-15 15:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
    );
    
    INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes)
    VALUES (
        'FL-TEST1', 'G-T2-E3',
        TO_TIMESTAMP('2026-10-15 14:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        TO_TIMESTAMP('2026-10-15 15:30:00', 'YYYY-MM-DD HH24:MI:SS'),
        15
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('CAUGHT EXPECTED ERROR: ' || SQLERRM);
END;
/

BEGIN
    INSERT INTO flights VALUES (
        'FL-TEST2', 'EK888', 'AL-EK', 'Airbus A380', 'Super', 'Arrival',
        'JFK', 'DXB', TO_TIMESTAMP('2026-10-15 16:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
    );

    INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes)
    VALUES (
        'FL-TEST2', 'G-T2-E2',
        TO_TIMESTAMP('2026-10-15 16:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        TO_TIMESTAMP('2026-10-15 17:30:00', 'YYYY-MM-DD HH24:MI:SS'),
        15
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('CAUGHT EXPECTED ERROR: ' || SQLERRM);
END;
/

BEGIN
    INSERT INTO flights VALUES (
        'FL-TEST3', 'FZ777', 'AL-FZ', 'Airbus A380', 'Super', 'Turnaround',
        'DOH', 'DXB', 
        TO_TIMESTAMP('2026-10-15 07:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        TO_TIMESTAMP('2026-10-15 08:30:00', 'YYYY-MM-DD HH24:MI:SS'),
        'Scheduled'
    );

    sp_allocate_flight(
        p_flight_id  => 'FL-TEST3',
        p_gate_id    => 'G-T3-A1',
        p_start_time => TO_TIMESTAMP('2026-10-15 07:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        p_end_time   => TO_TIMESTAMP('2026-10-15 08:30:00', 'YYYY-MM-DD HH24:MI:SS'),
        p_buffer_min => 15
    );
END;
/

SELECT 
    allocation_id,
    flight_id,
    gate_id,
    TO_CHAR(start_time, 'HH24:MI') || ' - ' || TO_CHAR(end_time, 'HH24:MI') AS slot,
    allocation_status,
    conflict_remarks
FROM gate_allocations
WHERE allocation_status = 'Conflict';

BEGIN
    sp_generate_daily_schedule;
END;
/
