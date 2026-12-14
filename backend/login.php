<?php
require __DIR__ . '/config.php';

requirePost();
$data = input();
$email = strtolower(trim(field($data, 'email')));
$password = field($data, 'password');

// Koneksi disimpan di variabel agar tidak tertutup sebelum query dijalankan.
$connection = db();
$query = $connection->prepare('SELECT id, name, email, password_hash, role FROM users WHERE email = ?');
$query->bind_param('s', $email);
$query->execute();
$row = $query->get_result()->fetch_assoc();

if (!$row || !password_verify($password, $row['password_hash'])) {
    respond(401, 'Email atau password salah');
}
$user = ['id' => (int) $row['id'], 'name' => $row['name'], 'email' => $row['email'], 'role' => $row['role']];
sendSession($connection, 200, 'Login berhasil', $user);
