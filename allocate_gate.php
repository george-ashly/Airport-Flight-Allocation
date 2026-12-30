<?php
require_once 'db_connect.php';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $flight_id   = $_POST['flight_id'];
    $gate_id     = $_POST['gate_id'];
    $start_time  = str_replace("T", " ", $_POST['start_time']) . ":00";
    $end_time    = str_replace("T", " ", $_POST['end_time']) . ":00";
    $buffer_min  = isset($_POST['buffer_minutes']) ? (int)$_POST['buffer_minutes'] : 15;

    // Fetch flight and gate details for rich confirmation / diagnosis
    $flight_info = null;
    $gate_info   = null;

    $q_flight = oci_parse($conn, "SELECT flight_number, aircraft_model, aircraft_size FROM flights WHERE flight_id = :fid");
    oci_bind_by_name($q_flight, ":fid", $flight_id);
    if (@oci_execute($q_flight)) {
        $flight_info = oci_fetch_assoc($q_flight);
    }
    oci_free_statement($q_flight);

    $q_gate = oci_parse($conn, "SELECT terminal_code, gate_number, max_aircraft_size, gate_status FROM gates WHERE gate_id = :gid");
    oci_bind_by_name($q_gate, ":gid", $gate_id);
    if (@oci_execute($q_gate)) {
        $gate_info = oci_fetch_assoc($q_gate);
    }
    oci_free_statement($q_gate);

    $sql = "BEGIN 
                sp_allocate_flight(
                    :p_flight_id, 
                    :p_gate_id, 
                    TO_TIMESTAMP(:p_start_time, 'YYYY-MM-DD HH24:MI:SS'), 
                    TO_TIMESTAMP(:p_end_time, 'YYYY-MM-DD HH24:MI:SS'), 
                    :p_buffer_min
                ); 
            END;";

    $stmt = oci_parse($conn, $sql);

    oci_bind_by_name($stmt, ":p_flight_id", $flight_id);
    oci_bind_by_name($stmt, ":p_gate_id", $gate_id);
    oci_bind_by_name($stmt, ":p_start_time", $start_time);
    oci_bind_by_name($stmt, ":p_end_time", $end_time);
    oci_bind_by_name($stmt, ":p_buffer_min", $buffer_min);

    $result = @oci_execute($stmt);

    echo "<!DOCTYPE html><html><head><meta charset='UTF-8'><title>Allocation Result</title>";
    echo "<link rel='preconnect' href='https://fonts.googleapis.com'>";
    echo "<link rel='preconnect' href='https://fonts.gstatic.com' crossorigin>";
    echo "<link href='https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&display=swap' rel='stylesheet'>";
    echo "<style>
        body { font-family: 'Outfit', sans-serif; background: #f4f7fb; margin: 0; padding: 30px; color: #1f2937; }
        .card { max-width: 680px; margin: 40px auto; padding: 30px; border-radius: 12px; background: #ffffff; box-shadow: 0 4px 14px rgba(0,0,0,0.08); text-align: center; }
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-weight: bold; font-size: 13px; text-transform: uppercase; }
        .badge-super { background: #e0e7ff; color: #4338ca; }
        .badge-heavy { background: #dbeafe; color: #1d4ed8; }
        .badge-medium { background: #d1fae5; color: #047857; }
        .badge-small { background: #fef3c7; color: #b45309; }
        .badge-success { background: #dcfce7; color: #15803d; }
        .detail-box { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 16px; margin: 20px 0; text-align: left; }
        .detail-row { display: flex; justify-content: space-between; margin-bottom: 8px; border-bottom: 1px dashed #e2e8f0; padding-bottom: 6px; }
        .detail-row:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }
        .btn { display: inline-block; padding: 11px 22px; background: #1677c8; color: #fff; text-decoration: none; border-radius: 6px; font-weight: bold; margin: 6px; }
        .btn:hover { background: #0f5f9e; }
        .btn-dark { background: #334155; }
        .btn-dark:hover { background: #1e293b; }
        .err-box { background: #fef2f2; border: 1px solid #fca5a5; padding: 16px; border-radius: 8px; text-align: left; color: #991b1b; font-family: monospace; font-size: 14px; margin: 15px 0; }
        .hierarchy { background: #f0fdf4; border: 1px solid #86efac; border-radius: 8px; padding: 12px; margin-top: 15px; font-size: 13px; text-align: left; color: #166534; }
    </style>";
    echo "</head><body><div class='card'>";

    if ($result) {
        echo "<h2 style='color:#16a34a; margin-top:0;'>✅ Success! Gate Allocated in Oracle DB</h2>";
        
        $f_num  = $flight_info ? htmlspecialchars($flight_info['FLIGHT_NUMBER']) : htmlspecialchars($flight_id);
        $f_mod  = $flight_info ? htmlspecialchars($flight_info['AIRCRAFT_MODEL']) : "Unknown Model";
        $f_size = $flight_info ? htmlspecialchars($flight_info['AIRCRAFT_SIZE']) : "Standard";
        $size_class = "badge-" . strtolower($f_size);

        $g_label = $gate_info ? htmlspecialchars($gate_info['TERMINAL_CODE'] . "-" . $gate_info['GATE_NUMBER']) : htmlspecialchars($gate_id);
        $g_max   = $gate_info ? htmlspecialchars($gate_info['MAX_AIRCRAFT_SIZE']) : "Compatible";

        echo "<div class='detail-box'>";
        echo "<div class='detail-row'><span><b>Flight:</b></span><span><b>$f_num</b> ($flight_id)</span></div>";
        echo "<div class='detail-row'><span><b>Aircraft Model:</b></span><span>$f_mod</span></div>";
        echo "<div class='detail-row'><span><b>Aircraft Size Category:</b></span><span><span class='badge $size_class'>$f_size</span></span></div>";
        echo "<div class='detail-row'><span><b>Assigned Gate:</b></span><span>Gate <b>$g_label</b> (Max Capacity: <b>$g_max</b>)</span></div>";
        echo "<div class='detail-row'><span><b>Scheduled Slot:</b></span><span>$start_time &rarr; $end_time</span></div>";
        echo "<div class='detail-row'><span><b>Ground Buffer:</b></span><span>$buffer_min minutes</span></div>";
        echo "<div class='detail-row'><span><b>Size Compatibility:</b></span><span><span class='badge badge-success'>PASSED (Gate $g_max &ge; Flight $f_size)</span></span></div>";
        echo "</div>";

        echo "<p style='color:#4b5563;'>The gate allocation procedure validated physical stand size and schedule availability successfully.</p>";
        echo "<a href='index.html' class='btn'>&larr; Return to Dashboard</a>";
    } else {
        $err = oci_error($stmt);
        $error_text = isset($err['message']) ? $err['message'] : "Unknown execution error";
        
        echo "<h2 style='color:#dc2626; margin-top:0;'>⚠️ Allocation Rejected by Oracle Validation</h2>";

        echo "<div class='err-box'>";
        echo nl2br(htmlspecialchars($error_text));
        echo "</div>";

        if (strpos($error_text, 'ORA-20002') !== false || strpos($error_text, 'SIZE MISMATCH') !== false) {
            echo "<div class='hierarchy'>";
            echo "<b>💡 Aircraft Size Compatibility Rule (ICAO / AGAS Logic):</b><br>";
            echo "A gate can only accommodate aircraft with size rank &le; gate max capacity:<br>";
            echo "<b>Super Gate (Rank 4)</b> &rarr; Accepts: Super, Heavy, Medium, Small<br>";
            echo "<b>Heavy Gate (Rank 3)</b> &rarr; Accepts: Heavy, Medium, Small (Cannot take Super)<br>";
            echo "<b>Medium Gate (Rank 2)</b> &rarr; Accepts: Medium, Small (Cannot take Heavy or Super)<br>";
            echo "<b>Small Gate (Rank 1)</b> &rarr; Accepts: Small only<br><br>";
            echo "<i>Solution: Choose a gate with capacity greater than or equal to this flight's size.</i>";
            echo "</div>";
        } elseif (strpos($error_text, 'ORA-20001') !== false) {
            echo "<div class='hierarchy' style='background:#fffbeb; border-color:#fcd34d; color:#92400e;'>";
            echo "<b>🛠️ Gate Maintenance Alert:</b><br>";
            echo "The selected gate is currently marked under Maintenance. Ground operations cannot dock aircraft at gates undergoing servicing. Please select an Available gate.";
            echo "</div>";
        }

        echo "<br><a href='index.html' class='btn btn-dark'>&larr; Return and Fix Selection</a>";
    }

    echo "</div></body></html>";
    oci_free_statement($stmt);
}

oci_close($conn);
?>
