<?php
require_once __DIR__ . '/../helpers/auth.php';
require_once __DIR__ . '/validate.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

[$doctorId, $date, $time, $quota] = readScheduleInput(getInput());
if ($date < date('Y-m-d')) fail('Tanggal sudah lewat.');

$db = getDB();
$cek = $db->prepare('SELECT id FROM schedules WHERE doctor_id = ? AND date = ? AND time = ?');
$cek->execute([$doctorId, $date, $time]);
if ($cek->fetch()) fail('Jadwal dokter pada tanggal dan jam itu sudah ada.', 409);

$db->prepare('INSERT INTO schedules (doctor_id, date, time, quota) VALUES (?, ?, ?, ?)')
   ->execute([$doctorId, $date, $time, $quota]);

ok(['id' => (int)$db->lastInsertId()], 'Jadwal berhasil ditambahkan.');
