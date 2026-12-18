<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
requireAdmin();

$today = date('Y-m-d');
$stmt = getDB()->prepare(
    'SELECT a.status, q.status AS queue_status
       FROM appointments a
       JOIN schedules s ON s.id = a.schedule_id
       LEFT JOIN queues q ON q.appointment_id = a.id
      WHERE s.date = ?'
);
$stmt->execute([$today]);

$stats = ['date' => $today, 'booking_today' => 0, 'waiting' => 0, 'done' => 0, 'cancelled' => 0];
foreach ($stmt->fetchAll() as $r) {
    if ($r['status'] === 'cancelled') { $stats['cancelled']++; continue; }
    $stats['booking_today']++;
    if ($r['status'] === 'done') $stats['done']++;
    elseif ($r['queue_status'] === 'waiting') $stats['waiting']++;
}
ok($stats);
