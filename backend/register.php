<?php
require __DIR__ . '/config.php';

requirePost();
$data = input();
$name = trim(field($data, 'name'));
$email = strtolower(trim(field($data, 'email')));
$password = field($data, 'password');

if (strlen($name) < 3 || strlen($name) > 100) {
    respond(422, 'Nama harus 3 sampai 100 karakter');
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 150) {
    respond(422, 'Email tidak valid');
}
if (strlen($password) < 6) {
    respond(422, 'Password minimal 6 karakter');
}

// Password tidak disimpan apa adanya, hanya hash-nya.
$hash = password_hash($password, PASSWORD_DEFAULT);
$connection = db();
try {
    // Prepared statement mencegah SQL injection.
    $query = $connection->prepare('INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)');
    $query->bind_param('sss', $name, $email, $hash);
    $query->execute();
} catch (mysqli_sql_exception $e) {
    if ($e->getCode() === 1062) {
        respond(409, 'Email sudah terdaftar');
    }
    respond(500, 'Registrasi gagal');
}
// Role selalu 'user'. Akun admin tidak bisa dibuat lewat aplikasi.
$user = ['id' => $connection->insert_id, 'name' => $name, 'email' => $email, 'role' => 'user'];
sendSession($connection, 201, 'Registrasi berhasil', $user);
