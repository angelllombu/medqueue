<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

$id = (int)(getInput()['id'] ?? 0);
$db = getDB();

$cek = $db->prepare('SELECT id FROM schedules WHERE id = ?');
$cek->execute([$id]);
if (!$cek->fetch()) fail('Jadwal tidak ditemukan.', 404);

$stmt = $db->prepare('SELECT COUNT(*) FROM appointments WHERE schedule_id = ?');
$stmt->execute([$id]);
if ((int)$stmt->fetchColumn() > 0) fail('Jadwal ini sudah punya riwayat booking, tidak dapat dihapus.', 409);

$db->prepare('DELETE FROM schedules WHERE id = ?')->execute([$id]);
ok(null, 'Jadwal berhasil dihapus.');
