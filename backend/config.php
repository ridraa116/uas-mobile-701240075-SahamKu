<?php
// Pengaturan database. Ini nilai bawaan XAMPP (user root tanpa password).
const DB_HOST = 'localhost';
const DB_USER = 'root';
const DB_PASS = '';
const DB_NAME = 'sahamku';

header('Content-Type: application/json; charset=utf-8');

function respond(int $status, string $message, array $data = []): void
{
    http_response_code($status);
    echo json_encode(['message' => $message] + $data);
    exit;
}

// Membaca body JSON yang dikirim aplikasi.
function input(): array
{
    $data = json_decode(file_get_contents('php://input'), true);
    return is_array($data) ? $data : [];
}

function field(array $data, string $key): string
{
    return is_string($data[$key] ?? null) ? $data[$key] : '';
}

function requirePost(): void
{
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        respond(405, 'Gunakan metode POST');
    }
}

function db(): mysqli
{
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    try {
        $connection = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
        $connection->set_charset('utf8mb4');
        return $connection;
    } catch (mysqli_sql_exception $e) {
        respond(500, 'Database tidak bisa dihubungi');
    }
}

// Membuat token login baru. Di database hanya disimpan hash-nya.
function sendSession(mysqli $connection, int $status, string $message, array $user): void
{
    $token = bin2hex(random_bytes(32));
    $hash = hash('sha256', $token);
    $query = $connection->prepare('UPDATE users SET token_hash = ? WHERE id = ?');
    $query->bind_param('si', $hash, $user['id']);
    $query->execute();
    respond($status, $message, ['user' => $user + ['token' => $token]]);
}

// Memastikan pengirim sudah login. Mengembalikan role: 'user' atau 'admin'.
function requireLogin(mysqli $connection): string
{
    $hash = hash('sha256', $_SERVER['HTTP_X_TOKEN'] ?? '');
    $query = $connection->prepare('SELECT role FROM users WHERE token_hash = ?');
    $query->bind_param('s', $hash);
    $query->execute();
    $row = $query->get_result()->fetch_assoc();
    if (!$row) {
        respond(401, 'Sesi berakhir. Silakan keluar lalu masuk lagi.');
    }
    return $row['role'];
}
