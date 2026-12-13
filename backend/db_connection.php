<?php
// Allow the Flutter app (web or mobile) to call this API
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Content-Type: application/json");

// Answer the browser's preflight request and stop
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$servername = "localhost"; // Change to your server's address
$username = "root"; // Change to your database username
$password = ""; // Change to your database password
$dbname = "math_game_db"; // Database name

// Create connection
$conn = new mysqli($servername, $username, $password, $dbname);

// Check connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
?>
    <?php
$servername = "localhost"; // Change to your server's address
$username = "root"; // Change to your database username
$password = ""; // Change to your database password
$dbname = "math_game_db"; // Database name

// Create connection
$conn = new mysqli($servername, $username, $password, $dbname);

// Check connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
?>
    
