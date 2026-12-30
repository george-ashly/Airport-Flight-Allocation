<?php
$db_user = "system";
$db_pass = "your_oracle_pass";
$db_host = "localhost/xe";

$conn = @oci_connect($db_user, $db_pass, $db_host);

if (!$conn) {
    $e = oci_error();
    die("<h3>Oracle Connection Failed:</h3><p style='color:red;'>" . htmlentities($e['message']) . "</p>
         <p>Check username/password or verify Oracle service is running.</p>");
}

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $flight_id   = $_POST['flight_id'];
    $gate_id     = $_POST['gate_id'];
    $start_time  = str_replace("T", " ", $_POST['start_time']) . ":00";
    $end_time    = str_replace("T", " ", $_POST['end_time']) . ":00";
    $buffer_min  = isset($_POST['buffer_minutes']) ? (int)$_POST['buffer_minutes'] : 15;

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

    if ($result) {
        echo "<center>";
        echo "<h2 style='color:green;'> Success! Flight Successfully Allocated in Oracle DB.</h2>";
        echo "<p>Flight <b>$flight_id</b> docked to Gate <b>$gate_id</b>.</p>";
        echo "<a href='index.html'>← Return to Airport Dashboard</a>";
        echo "</center>";
    } else {
        $err = oci_error($stmt);
        echo "<center>";
        echo "<h2 style='color:red;'>⚠️ Database Error / Trigger Rejection:</h2>";
        echo "<p style='color:red; font-weight:bold; font-size:16px;'>" . htmlentities($err['message']) . "</p>";
        echo "<a href='index.html'>← Try Again</a>";
        echo "</center>";
    }

    oci_free_statement($stmt);
}

oci_close($conn);
?>
