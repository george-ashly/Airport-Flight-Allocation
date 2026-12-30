DELETE FROM gate_allocations;
DELETE FROM flights;
DELETE FROM gates;
DELETE FROM airlines;

INSERT INTO airlines VALUES ('AL-EK', 'Emirates', 'EK', 'United Arab Emirates');
INSERT INTO airlines VALUES ('AL-BA', 'British Airways', 'BA', 'United Kingdom');
INSERT INTO airlines VALUES ('AL-LH', 'Lufthansa', 'LH', 'Germany');
INSERT INTO airlines VALUES ('AL-FZ', 'flydubai', 'FZ', 'United Arab Emirates');

INSERT INTO gates VALUES ('G-T3-A1', 'T3', 'A1', 'Super',  'Available');
INSERT INTO gates VALUES ('G-T3-B1', 'T3', 'B1', 'Heavy',  'Available');
INSERT INTO gates VALUES ('G-T1-C1', 'T1', 'C1', 'Heavy',  'Available');
INSERT INTO gates VALUES ('G-T1-C2', 'T1', 'C2', 'Medium', 'Available');
INSERT INTO gates VALUES ('G-T2-E1', 'T2', 'E1', 'Medium', 'Available');
INSERT INTO gates VALUES ('G-T2-E2', 'T2', 'E2', 'Small',  'Available');
INSERT INTO gates VALUES ('G-T2-E3', 'T2', 'E3', 'Medium', 'Maintenance');

INSERT INTO flights VALUES (
    'FL-101', 'EK002', 'AL-EK', 'Airbus A380', 'Super', 'Arrival',
    'LHR', 'DXB',
    TO_TIMESTAMP('2026-10-15 06:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
);
INSERT INTO flights VALUES (
    'FL-102', 'BA107', 'AL-BA', 'Boeing 777', 'Heavy', 'Turnaround',
    'LHR', 'DXB',
    TO_TIMESTAMP('2026-10-15 07:15:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);
INSERT INTO flights VALUES (
    'FL-103', 'LH630', 'AL-LH', 'Airbus A350', 'Heavy', 'Turnaround',
    'FRA', 'DXB',
    TO_TIMESTAMP('2026-10-15 08:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 10:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);
INSERT INTO flights VALUES (
    'FL-104', 'FZ015', 'AL-FZ', 'Boeing 737', 'Medium', 'Turnaround',
    'KWI', 'DXB',
    TO_TIMESTAMP('2026-10-15 08:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);
INSERT INTO flights VALUES (
    'FL-105', 'FZ991', 'AL-FZ', 'ATR-72', 'Small', 'Arrival',
    'OMRK', 'DXB',
    TO_TIMESTAMP('2026-10-15 07:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
);
INSERT INTO flights VALUES (
    'FL-106', 'EK501', 'AL-EK', 'Boeing 777', 'Heavy', 'Departure',
    'DXB', 'BOM',
    NULL, TO_TIMESTAMP('2026-10-15 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-107', 'EK201', 'AL-EK', 'Airbus A380', 'Super', 'Departure',
    'DXB', 'JFK',
    NULL, TO_TIMESTAMP('2026-10-15 08:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-108', 'BA108', 'AL-BA', 'Boeing 787-9', 'Heavy', 'Arrival',
    'LHR', 'DXB',
    TO_TIMESTAMP('2026-10-15 09:15:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-109', 'LH631', 'AL-LH', 'Airbus A330', 'Heavy', 'Departure',
    'DXB', 'FRA',
    NULL, TO_TIMESTAMP('2026-10-15 13:45:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-110', 'FZ215', 'AL-FZ', 'Boeing 737', 'Medium', 'Turnaround',
    'MCT', 'DXB',
    TO_TIMESTAMP('2026-10-15 11:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 12:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-111', 'EK384', 'AL-EK', 'Boeing 777', 'Heavy', 'Turnaround',
    'BKK', 'DXB',
    TO_TIMESTAMP('2026-10-15 12:45:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 15:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-112', 'FZ841', 'AL-FZ', 'Boeing 737', 'Medium', 'Arrival',
    'RUH', 'DXB',
    TO_TIMESTAMP('2026-10-15 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-113', 'FZ992', 'AL-FZ', 'ATR-72', 'Small', 'Departure',
    'DXB', 'OMRK',
    NULL, TO_TIMESTAMP('2026-10-15 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-114', 'EK005', 'AL-EK', 'Airbus A380', 'Super', 'Turnaround',
    'MUC', 'DXB',
    TO_TIMESTAMP('2026-10-15 14:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 17:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-115', 'BA110', 'AL-BA', 'Boeing 777', 'Heavy', 'Departure',
    'DXB', 'LHR',
    NULL, TO_TIMESTAMP('2026-10-15 16:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Scheduled'
);

INSERT INTO flights VALUES (
    'FL-116', 'LH632', 'AL-LH', 'Airbus A350', 'Heavy', 'Arrival',
    'MUC', 'DXB',
    TO_TIMESTAMP('2026-10-15 17:15:00', 'YYYY-MM-DD HH24:MI:SS'), NULL, 'Scheduled'
);
INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks)
VALUES (
    'FL-101', 'G-T3-A1',
    TO_TIMESTAMP('2026-10-15 06:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 07:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    20, 'Assigned', NULL
);
INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks)
VALUES (
    'FL-102', 'G-T3-B1',
    TO_TIMESTAMP('2026-10-15 07:15:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 09:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    15, 'Assigned', NULL
);
INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks)
VALUES (
    'FL-103', 'G-T1-C1',
    TO_TIMESTAMP('2026-10-15 08:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 10:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    20, 'Assigned', NULL
);
INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks)
VALUES (
    'FL-104', 'G-T2-E1',
    TO_TIMESTAMP('2026-10-15 08:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 10:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    15, 'Assigned', NULL
);
INSERT INTO gate_allocations (flight_id, gate_id, start_time, end_time, buffer_minutes, allocation_status, conflict_remarks)
VALUES (
    'FL-105', 'G-T2-E2',
    TO_TIMESTAMP('2026-10-15 07:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    TO_TIMESTAMP('2026-10-15 08:15:00', 'YYYY-MM-DD HH24:MI:SS'),
    15, 'Assigned', NULL
);

COMMIT;
