SELECT 
    f.flight_number,
    al.airline_name,
    f.aircraft_model,
    f.aircraft_size,
    f.origin_airport || ' -> ' || f.dest_airport AS route,
    NVL(g.terminal_code, 'N/A') AS terminal,
    NVL(g.gate_number, 'UNASSIGNED') AS gate,
    TO_CHAR(ga.start_time, 'HH24:MI') || ' - ' || TO_CHAR(ga.end_time, 'HH24:MI') AS gate_slot,
    ga.allocation_status,
    NVL(ga.conflict_remarks, 'None') AS remarks
FROM flights f
JOIN airlines al ON f.airline_id = al.airline_id
LEFT JOIN gate_allocations ga ON f.flight_id = ga.flight_id
LEFT JOIN gates g ON ga.gate_id = g.gate_id
ORDER BY ga.start_time NULLS LAST;

SELECT 
    ga1.gate_id,
    g.terminal_code,
    g.gate_number,
    f1.flight_number AS flight_1,
    TO_CHAR(ga1.start_time, 'HH24:MI') || ' - ' || TO_CHAR(ga1.end_time, 'HH24:MI') AS slot_flight_1,
    f2.flight_number AS flight_2,
    TO_CHAR(ga2.start_time, 'HH24:MI') || ' - ' || TO_CHAR(ga2.end_time, 'HH24:MI') AS slot_flight_2
FROM gate_allocations ga1
JOIN gate_allocations ga2 ON ga1.gate_id = ga2.gate_id AND ga1.allocation_id < ga2.allocation_id
JOIN gates g ON ga1.gate_id = g.gate_id
JOIN flights f1 ON ga1.flight_id = f1.flight_id
JOIN flights f2 ON ga2.flight_id = f2.flight_id
WHERE (ga1.start_time <= ga2.end_time + NUMTODSINTERVAL(ga2.buffer_minutes, 'MINUTE'))
  AND (ga2.start_time <= ga1.end_time + NUMTODSINTERVAL(ga1.buffer_minutes, 'MINUTE'));

SELECT 
    ga.allocation_id,
    f.flight_number,
    al.airline_name,
    f.aircraft_model,
    ga.gate_id,
    ga.allocation_status,
    ga.conflict_remarks
FROM gate_allocations ga
JOIN flights f ON ga.flight_id = f.flight_id
JOIN airlines al ON f.airline_id = al.airline_id
WHERE ga.allocation_status = 'Conflict';

SELECT 
    f.flight_id,
    f.flight_number,
    al.airline_name,
    f.aircraft_model,
    f.aircraft_size,
    NVL(TO_CHAR(f.scheduled_arrival, 'HH24:MI'), '--:--') AS sched_arrival,
    NVL(TO_CHAR(f.scheduled_departure, 'HH24:MI'), '--:--') AS sched_departure
FROM flights f
JOIN airlines al ON f.airline_id = al.airline_id
WHERE NOT EXISTS (
    SELECT 1 FROM gate_allocations ga WHERE ga.flight_id = f.flight_id
);

SELECT 
    g.gate_id,
    g.terminal_code,
    g.gate_number,
    g.max_aircraft_size,
    g.gate_status,
    COUNT(ga.allocation_id) AS total_flights_docked,
    NVL(ROUND(SUM((CAST(ga.end_time AS DATE) - CAST(ga.start_time AS DATE)) * 24), 2), 0) AS total_occupied_hours
FROM gates g
LEFT JOIN gate_allocations ga ON g.gate_id = ga.gate_id AND ga.allocation_status != 'Conflict'
GROUP BY g.gate_id, g.terminal_code, g.gate_number, g.max_aircraft_size, g.gate_status
ORDER BY total_occupied_hours DESC;

SELECT 
    g.gate_id,
    g.terminal_code,
    g.gate_number,
    g.max_aircraft_size
FROM gates g
WHERE g.gate_status = 'Available'
  AND g.max_aircraft_size IN ('Heavy', 'Super')
  AND NOT EXISTS (
      SELECT 1 
      FROM gate_allocations ga
      WHERE ga.gate_id = g.gate_id
        AND ga.allocation_status != 'Conflict'
        AND ga.start_time < TO_TIMESTAMP('2026-10-15 13:00:00', 'YYYY-MM-DD HH24:MI:SS') + NUMTODSINTERVAL(15, 'MINUTE')
        AND ga.end_time > TO_TIMESTAMP('2026-10-15 11:00:00', 'YYYY-MM-DD HH24:MI:SS') - NUMTODSINTERVAL(15, 'MINUTE')
  );
