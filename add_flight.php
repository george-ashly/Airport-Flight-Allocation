<?php
require_once 'db_connect.php';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $flight_number  = strtoupper(trim($_POST['flight_number']));
    $airline_id     = $_POST['airline_id'];
    $aircraft_model = trim($_POST['aircraft_model']);
    $aircraft_size  = $_POST['aircraft_size'];
    $flight_nature  = $_POST['flight_nature'];
    $origin_airport = strtoupper(trim($_POST['origin']));
    $dest_airport   = strtoupper(trim($_POST['dest']));
    
    $flight_id      = "FL-" . rand(300, 999);

    $sql = "INSERT INTO flights (
                flight_id, flight_number, airline_id, aircraft_model, 
                aircraft_size, flight_nature, origin_airport, dest_airport, flight_status
            ) VALUES (
                :p_id, :p_fnum, :p_airline, :p_model, 
                :p_size, :p_nature, :p_orig, :p_dest, 'Scheduled'
            )";

    $stmt = oci_parse($conn, $sql);

    oci_bind_by_name($stmt, ":p_id", $flight_id);
    oci_bind_by_name($stmt, ":p_fnum", $flight_number);
    oci_bind_by_name($stmt, ":p_airline", $airline_id);
    oci_bind_by_name($stmt, ":p_model", $aircraft_model);
    oci_bind_by_name($stmt, ":p_size", $aircraft_size);
    oci_bind_by_name($stmt, ":p_nature", $flight_nature);
    oci_bind_by_name($stmt, ":p_orig", $origin_airport);
    oci_bind_by_name($stmt, ":p_dest", $dest_airport);

    $result = @oci_execute($stmt, OCI_COMMIT_ON_SUCCESS);

    echo "<!DOCTYPE html><html><head><meta charset='UTF-8'><title>Flight Registration Result</title>";
    echo "<link rel='preconnect' href='https://fonts.googleapis.com'>";
    echo "<link rel='preconnect' href='https://fonts.gstatic.com' crossorigin>";
    echo "<link href='https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&display=swap' rel='stylesheet'>";
    echo "<style>
        body { font-family: 'Outfit', sans-serif; background: #f4f7fb; margin: 0; padding: 30px; color: #1f2937; }
        .card { max-width: 650px; margin: 40px auto; padding: 30px; border-radius: 12px; background: #ffffff; box-shadow: 0 4px 14px rgba(0,0,0,0.08); text-align: center; }
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-weight: bold; font-size: 13px; text-transform: uppercase; }
        .badge-super { background: #e0e7ff; color: #4338ca; }
        .badge-heavy { background: #dbeafe; color: #1d4ed8; }
        .badge-medium { background: #d1fae5; color: #047857; }
        .badge-small { background: #fef3c7; color: #b45309; }
        .detail-box { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 16px; margin: 20px 0; text-align: left; }
        .detail-row { display: flex; justify-content: space-between; margin-bottom: 8px; border-bottom: 1px dashed #e2e8f0; padding-bottom: 6px; }
        .detail-row:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }
        .btn { display: inline-block; padding: 11px 22px; background: #1677c8; color: #fff; text-decoration: none; border-radius: 6px; font-weight: bold; }
        .btn:hover { background: #0f5f9e; }
        .err-box { background: #fef2f2; border: 1px solid #fca5a5; padding: 16px; border-radius: 8px; text-align: left; color: #991b1b; font-family: monospace; font-size: 14px; margin: 15px 0; }
    </style>";
    echo "</head><body><div class='card'>";

    if ($result) {
        $size_class = "badge-" . strtolower($aircraft_size);
        echo "<h2 style='color:#16a34a; margin-top:0;'>✅ Success! New Flight Saved in Oracle DB</h2>";
        echo "<div class='detail-box'>";
        echo "<div class='detail-row'><span><b>Flight Number:</b></span><span><b>" . htmlspecialchars($flight_number) . "</b> (Assigned ID: " . htmlspecialchars($flight_id) . ")</span></div>";
        echo "<div class='detail-row'><span><b>Aircraft Model:</b></span><span>" . htmlspecialchars($aircraft_model) . "</span></div>";
        echo "<div class='detail-row'><span><b>Aircraft Size Category:</b></span><span><span class='badge $size_class'>" . htmlspecialchars($aircraft_size) . "</span></span></div>";
        echo "<div class='detail-row'><span><b>Flight Nature:</b></span><span>" . htmlspecialchars($flight_nature) . "</span></div>";
        echo "<div class='detail-row'><span><b>Route:</b></span><span>" . htmlspecialchars($origin_airport) . " &rarr; " . htmlspecialchars($dest_airport) . "</span></div>";
        echo "<div class='detail-row'><span><b>Initial Status:</b></span><span>Scheduled</span></div>";
        echo "</div>";
        echo "<p style='color:#4b5563; font-size:14px;'>This flight is now registered and available for gate allocation matching its <b>" . htmlspecialchars($aircraft_size) . "</b> size requirement.</p>";
        echo "<a href='index.html' class='btn'>&larr; Return to Airport Dashboard</a>";
    } else {
        $err = oci_error($stmt);
        $error_text = isset($err['message']) ? $err['message'] : "Unknown insert error";
        echo "<h2 style='color:#dc2626; margin-top:0;'>⚠️ Database Insert Error</h2>";
        echo "<div class='err-box'>" . nl2br(htmlspecialchars($error_text)) . "</div>";
        echo "<a href='index.html' class='btn' style='background:#334155;'>&larr; Try Again</a>";
    }

    echo "</div></body></html>";
    oci_free_statement($stmt);
}

oci_close($conn);
?>
