<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

$in = getInput();
$id = (int)($in['appointment_id'] ?? 0);
$status = (string)($in['status'] ?? '');
if (!in_array($status, ['called', 'done', 'skipped'], true)) fail('Status harus called, done, atau skipped.');

$db = getDB();
$stmt = $db->prepare('SELECT id, schedule_id, status FROM appointments WHERE id = ?');
$stmt->execute([$id]);
$app = $stmt->fetch();
if (!$app) fail('Booking tidak ditemukan.', 404);
if ($app['status'] !== 'booked') fail('Booking ini sudah selesai atau dibatalkan.', 409);

$db->beginTransaction();
$db->prepare('SELECT id FROM schedules WHERE id = ? FOR UPDATE')->execute([$app['schedule_id']]);

if ($status === 'called') {
    $stmt = $db->prepare(
        "SELECT q.queue_number FROM queues q
           JOIN appointments a ON a.id = q.appointment_id
          WHERE a.schedule_id = ? AND q.status = 'called' AND a.status = 'booked' AND a.id <> ?"
    );
    $stmt->execute([$app['schedule_id'], $id]);
    $lain = $stmt->fetchColumn();
    if ($lain) {
        $db->rollBack();
        fail("Nomor $lain masih dipanggil. Tekan Selesai atau Lewati dulu.", 409);
    }
}

$db->prepare('UPDATE queues SET status = ? WHERE appointment_id = ?')->execute([$status, $id]);
if ($status === 'done') {
    $db->prepare("UPDATE appointments SET status = 'done' WHERE id = ?")->execute([$id]);
}
$db->commit();

ok(null, 'Status antrean diperbarui.');
