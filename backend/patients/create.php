<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

$in = getInput();
$name = trim($in['name'] ?? '');
$phone = trim($in['phone'] ?? '');

if ($name === '') fail('Nama wajib diisi.');
if ($phone !== '' && !preg_match('/^\+?[0-9]{8,15}$/', $phone)) fail('Nomor HP tidak valid (8-15 angka).');

// Pasien walk-in: tidak punya akun (user_id NULL)
$db = getDB();
$db->prepare('INSERT INTO patients (user_id, name, phone) VALUES (NULL, ?, ?)')
   ->execute([$name, $phone !== '' ? $phone : null]);

ok(['id' => (int)$db->lastInsertId()], 'Pasien berhasil ditambahkan.');
