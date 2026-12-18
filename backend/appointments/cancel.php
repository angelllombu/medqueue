<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
$user = requireLogin();
$id = (int)(getInput()['appointment_id'] ?? 0);

$db = getDB();
$stmt = $db->prepare(
    'SELECT a.id, a.status, p.user_id, q.status AS queue_status
       FROM appointments a
       JOIN patients p ON p.id = a.patient_id
       LEFT JOIN queues q ON q.appointment_id = a.id
      WHERE a.id = ?'
);
$stmt->execute([$id]);
$row = $stmt->fetch();

// Pasien hanya boleh membatalkan miliknya sendiri
if (!$row || ($user['role'] !== 'admin' && (int)$row['user_id'] !== (int)$user['id'])) {
    fail('Booking tidak ditemukan.', 404);
}
if ($row['status'] !== 'booked') fail('Hanya booking berstatus booked yang bisa dibatalkan.', 409);
if ($row['queue_status'] === 'called') fail('Antrean sedang dipanggil, tidak bisa dibatalkan.', 409);

$db->beginTransaction();
$db->prepare("UPDATE appointments SET status = 'cancelled' WHERE id = ?")->execute([$id]);
$db->prepare("UPDATE queues SET status = 'skipped' WHERE appointment_id = ?")->execute([$id]);
$db->commit();

ok(null, 'Booking dibatalkan.');
