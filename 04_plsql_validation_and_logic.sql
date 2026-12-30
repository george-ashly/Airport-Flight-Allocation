SET SERVEROUTPUT ON;

CREATE OR REPLACE FUNCTION fn_size_rank(p_size IN VARCHAR2)
RETURN NUMBER DETERMINISTIC
IS
BEGIN
    CASE UPPER(TRIM(p_size))
        WHEN 'SUPER'  THEN RETURN 4;
        WHEN 'HEAVY'  THEN RETURN 3;
        WHEN 'MEDIUM' THEN RETURN 2;
        WHEN 'SMALL'  THEN RETURN 1;
        ELSE RETURN 0;
    END CASE;
END fn_size_rank;
/

CREATE OR REPLACE FUNCTION fn_is_size_compatible(
    p_gate_max_size   IN VARCHAR2,
    p_aircraft_size   IN VARCHAR2
) RETURN NUMBER
IS
BEGIN
    IF fn_size_rank(p_gate_max_size) >= fn_size_rank(p_aircraft_size) THEN
        RETURN 1; 
    ELSE
        RETURN 0; 
    END IF;
END fn_is_size_compatible;
/

CREATE OR REPLACE FUNCTION fn_check_gate_free(
    p_gate_id      IN VARCHAR2,
    p_start_time   IN TIMESTAMP,
    p_end_time     IN TIMESTAMP,
    p_buffer_min   IN NUMBER DEFAULT 15
) RETURN NUMBER
IS
    v_clash_count NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_clash_count
    FROM gate_allocations ga
    WHERE ga.gate_id = p_gate_id
      AND ga.allocation_status != 'Conflict'
      AND (p_start_time <= ga.end_time + NUMTODSINTERVAL(ga.buffer_minutes, 'MINUTE'))
      AND (ga.start_time <= p_end_time + NUMTODSINTERVAL(p_buffer_min, 'MINUTE'));
      
    IF v_clash_count > 0 THEN
        RETURN 0; 
    ELSE
        RETURN 1; 
    END IF;
END fn_check_gate_free;
/

CREATE OR REPLACE TRIGGER trg_validate_gate_assignment
BEFORE INSERT OR UPDATE ON gate_allocations
FOR EACH ROW
DECLARE
    v_gate_status     VARCHAR2(15);
    v_gate_max_size   VARCHAR2(10);
    v_flight_number   VARCHAR2(10);
    v_aircraft_size   VARCHAR2(10);
BEGIN
    SELECT gate_status, max_aircraft_size
    INTO v_gate_status, v_gate_max_size
    FROM gates
    WHERE gate_id = :NEW.gate_id;

    IF v_gate_status = 'Maintenance' THEN
        RAISE_APPLICATION_ERROR(-20001, 'GATE REJECTED: Gate ' || :NEW.gate_id || ' is currently under MAINTENANCE.');
    END IF;

    SELECT flight_number, aircraft_size
    INTO v_flight_number, v_aircraft_size
    FROM flights
    WHERE flight_id = :NEW.flight_id;

    IF fn_is_size_compatible(v_gate_max_size, v_aircraft_size) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'SIZE MISMATCH: Flight ' || v_flight_number || ' (' || v_aircraft_size || 
                                        ') exceeds max capacity of Gate ' || :NEW.gate_id || ' (' || v_gate_max_size || ').');
    END IF;
END trg_validate_gate_assignment;
/

CREATE OR REPLACE PROCEDURE sp_allocate_flight (
    p_flight_id    IN VARCHAR2,
    p_gate_id      IN VARCHAR2,
    p_start_time   IN TIMESTAMP,
    p_end_time     IN TIMESTAMP,
    p_buffer_min   IN NUMBER DEFAULT 15
)
IS
    v_is_free NUMBER;
    v_flight_num VARCHAR2(10);
BEGIN
    SELECT flight_number INTO v_flight_num FROM flights WHERE flight_id = p_flight_id;

    v_is_free := fn_check_gate_free(p_gate_id, p_start_time, p_end_time, p_buffer_min);

    IF v_is_free = 1 THEN
        INSERT INTO gate_allocations (
            flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks
        ) VALUES (
            p_flight_id, p_gate_id, p_start_time, p_end_time, p_buffer_min, 'Assigned', NULL
        );
        DBMS_OUTPUT.PUT_LINE('[SUCCESS] Flight ' || v_flight_num || ' successfully assigned to Gate ' || p_gate_id);
    ELSE
        INSERT INTO gate_allocations (
            flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks
        ) VALUES (
            p_flight_id, p_gate_id, p_start_time, p_end_time, p_buffer_min, 'Conflict', 
            'Schedule overlap detected on gate ' || p_gate_id
        );
        DBMS_OUTPUT.PUT_LINE('[CONFLICT] Flight ' || v_flight_num || ' flagged with CONFLICT on Gate ' || p_gate_id || ' (Overlap detected).');
    END IF;
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('[ERROR] Flight ' || p_flight_id || ' already has an existing allocation record.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[TRIGGER REJECTION] ' || SQLERRM);
END sp_allocate_flight;
/

CREATE OR REPLACE PROCEDURE sp_generate_daily_schedule
IS
    CURSOR cur_schedule IS
        SELECT 
            f.flight_number,
            al.airline_name,
            f.aircraft_model,
            f.aircraft_size,
            g.terminal_code,
            g.gate_number,
            TO_CHAR(ga.start_time, 'HH24:MI') AS start_t,
            TO_CHAR(ga.end_time, 'HH24:MI')   AS end_t,
            ga.allocation_status,
            NVL(ga.conflict_remarks, 'Normal') AS remarks
        FROM gate_allocations ga
        JOIN flights f ON ga.flight_id = f.flight_id
        JOIN airlines al ON f.airline_id = al.airline_id
        JOIN gates g ON ga.gate_id = g.gate_id
        ORDER BY g.terminal_code, g.gate_number, ga.start_time;

    r_row cur_schedule%ROWTYPE;
    v_total NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD('=', 85, '='));
    DBMS_OUTPUT.PUT_LINE('AIRPORT DAILY GATE ALLOCATION & CONFLICT STATUS REPORT');
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 85, '-'));
    DBMS_OUTPUT.PUT_LINE(RPAD('FLIGHT', 8) || RPAD('AIRLINE', 16) || RPAD('AIRCRAFT', 14) || 
                         RPAD('GATE', 8) || RPAD('TIME SLOT', 16) || RPAD('STATUS', 10) || 'REMARKS');
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 85, '-'));

    OPEN cur_schedule;
    LOOP
        FETCH cur_schedule INTO r_row;
        EXIT WHEN cur_schedule%NOTFOUND;

        v_total := v_total + 1;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(r_row.flight_number, 8) ||
            RPAD(r_row.airline_name, 16) ||
            RPAD(r_row.aircraft_model, 14) ||
            RPAD(r_row.terminal_code || '-' || r_row.gate_number, 8) ||
            RPAD(r_row.start_t || ' - ' || r_row.end_t, 16) ||
            RPAD(r_row.allocation_status, 10) ||
            r_row.remarks
        );
    END LOOP;
    CLOSE cur_schedule;

    DBMS_OUTPUT.PUT_LINE(RPAD('=', 85, '='));
    DBMS_OUTPUT.PUT_LINE('TOTAL ALLOCATIONS REPORTED: ' || v_total);
    DBMS_OUTPUT.PUT_LINE(RPAD('=', 85, '='));
END sp_generate_daily_schedule;
/
