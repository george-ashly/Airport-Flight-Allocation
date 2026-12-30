
<?php
$db_user = "ashly";
$db_pass = "OracleDB";

$hosts_to_try = [
    "localhost:1521/XEPDB1",
    "localhost/XEPDB1",
    "localhost/xe",
    "localhost:1521/xe"
];

if (!function_exists('oci_connect')) {
    die("<div style='font-family:sans-serif; max-width:650px; margin:50px auto; padding:20px; border:2px solid #ff4444; border-radius:8px; background:#fff5f5;'>
        <h2 style='color:#cc0000; margin-top:0;'>⚠️ Oracle OCI8 Extension is Disabled in XAMPP</h2>
        <p>Your XAMPP Apache is running, but it cannot talk to Oracle because the <code>oci8</code> module is commented out in <code>php.ini</code>.</p>
        <p><b>Quick Fix:</b></p>
        <ol>
            <li>In XAMPP Control Panel, click <b>Config</b> next to Apache &rarr; select <b>PHP (php.ini)</b>.</li>
            <li>Press <b>Ctrl + F</b> and search for: <code>;extension=oci8_12c</code></li>
            <li>Delete the <code>;</code> so it becomes: <code>extension=oci8_12c</code></li>
            <li>Save the file, then <b>Stop and Start Apache</b> in XAMPP.</li>
        </ol>
        <br><a href='index.html' style='display:inline-block; padding:8px 15px; background:#333; color:#fff; text-decoration:none; border-radius:4px;'>&larr; Back to Dashboard</a>
    </div>");
}

$conn = false;
foreach ($hosts_to_try as $host) {
    $conn = @oci_connect($db_user, $db_pass, $host);
    if ($conn) {
        break;
    }
}

if (!$conn) {
    $e = oci_error();
    $err_msg = isset($e['message']) ? $e['message'] : "Could not connect to Oracle Listener";
    die("<div style='font-family:sans-serif; max-width:650px; margin:50px auto; padding:20px; border:2px solid #ff9900; border-radius:8px; background:#fffdf5;'>
        <h2 style='color:#d97706; margin-top:0;'>⚠️ Oracle Database Connection Failed</h2>
        <p><b>Error Message:</b> <span style='color:red; font-weight:bold;'>" . htmlentities($err_msg) . "</span></p>
        <p><b>Tips to fix:</b></p>
        <ul>
            <li>Open <code>db_connect.php</code> in line 7 and set <code>\$db_pass</code> to your actual Oracle password (e.g. <code>system</code> or <code>1234</code>).</li>
            <li>Verify your Oracle Database service is running in Windows Services.</li>
        </ul>
        <br><a href='index.html' style='display:inline-block; padding:8px 15px; background:#333; color:#fff; text-decoration:none; border-radius:4px;'>&larr; Back to Dashboard</a>
    </div>");
}
?>
