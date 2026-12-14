<?php
// Buka dari browser HP untuk memastikan HP bisa menjangkau laptop.
require __DIR__ . '/config.php';
db();
respond(200, 'Server SahamKu aktif');
