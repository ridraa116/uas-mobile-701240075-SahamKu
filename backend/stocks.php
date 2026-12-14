<?php
// GET = daftar saham (semua yang login). POST, PUT, DELETE = khusus admin.
require __DIR__ . '/config.php';

$connection = db();
$role = requireLogin($connection);
$method = $_SERVER['REQUEST_METHOD'];
$id = (int) ($_GET['id'] ?? 0);

if ($method === 'GET') {
    $rows = $connection->query('SELECT * FROM stocks ORDER BY code')->fetch_all(MYSQLI_ASSOC);
    $stocks = array_map(fn ($r) => [
        'id' => (int) $r['id'],
        'code' => $r['code'],
        'name' => $r['name'],
        'price' => (int) $r['price'],
        'previous_price' => (int) $r['previous_price'],
        'is_active' => (bool) $r['is_active'],
    ], $rows);
    respond(200, 'OK', ['stocks' => $stocks]);
}

if ($role !== 'admin') {
    respond(403, 'Hanya admin yang boleh mengubah data saham');
}

if ($method === 'DELETE') {
    // Saham hanya dinonaktifkan agar user yang memilikinya masih bisa menjual.
    $query = $connection->prepare('UPDATE stocks SET is_active = 0 WHERE id = ?');
    $query->bind_param('i', $id);
    $query->execute();
    respond(200, 'Saham dihapus');
}

if ($method !== 'POST' && $method !== 'PUT') {
    respond(405, 'Metode tidak didukung');
}

$data = input();
$code = strtoupper(trim(field($data, 'code')));
$name = trim(field($data, 'name'));
$price = $data['price'] ?? null;

if (!preg_match('/^[A-Z]{4}$/', $code)) {
    respond(422, 'Kode harus 4 huruf');
}
if (strlen($name) < 3 || strlen($name) > 100) {
    respond(422, 'Nama harus 3 sampai 100 karakter');
}
if (!is_int($price) || $price < 50 || $price > 10000000) {
    respond(422, 'Harga harus 50 sampai 10.000.000');
}

try {
    if ($method === 'PUT') {
        // previous_price diisi harga lama hanya bila harga berubah.
        // Urutan penting: previous_price dihitung sebelum price diganti.
        $query = $connection->prepare(
            'UPDATE stocks SET previous_price = IF(price = ?, previous_price, price),
             code = ?, name = ?, price = ? WHERE id = ? AND is_active = 1'
        );
        $query->bind_param('issii', $price, $code, $name, $price, $id);
        $query->execute();
    } else {
        // Kode yang pernah dihapus diaktifkan kembali.
        $query = $connection->prepare(
            'UPDATE stocks SET name = ?, previous_price = price, price = ?, is_active = 1
             WHERE code = ? AND is_active = 0'
        );
        $query->bind_param('sis', $name, $price, $code);
        $query->execute();
        if ($query->affected_rows === 0) {
            $query = $connection->prepare(
                'INSERT INTO stocks (code, name, price, previous_price) VALUES (?, ?, ?, ?)'
            );
            $query->bind_param('ssii', $code, $name, $price, $price);
            $query->execute();
        }
    }
} catch (mysqli_sql_exception $e) {
    if ($e->getCode() === 1062) {
        respond(409, 'Kode saham sudah dipakai');
    }
    respond(500, 'Gagal menyimpan saham');
}
respond(200, 'Saham disimpan');
