<?php
include 'db_connection.php';

$data = json_decode(file_get_contents('php://input'), true);
$user_id = $data['user_id'];
$equation = $data['equation'];
$user_answer = $data['userAnswer'];
$is_correct = $data['correct'] ? 1 : 0;

$stmt = $conn->prepare("INSERT INTO game_data (user_id, equation, user_answer, is_correct) VALUES (?, ?, ?, ?)");
$stmt->bind_param("issi", $user_id, $equation, $user_answer, $is_correct);

if ($stmt->execute()) {
    echo json_encode(['status' => 'success']);
} else {
    echo json_encode(['status' => 'error', 'message' => 'Failed to save game data.']);
}

$stmt->close();
$conn->close();
?>
