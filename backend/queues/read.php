<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
$user = requireLogin();
$id = (int)($_GET['appointment_id'] ?? 0);

$db = getDB();
$stmt = $db->prepare(
    'SELECT q.id AS queue_id, q.queue_number, q.status, a.id AS appointment_id,
            a.status AS appointment_status, a.schedule_id, p.user_id,
            d.name AS doctor_name, d.specialization, s.date, s.time
       FROM appointments a
       JOIN queues q    ON q.appointment_id = a.id
       JOIN patients p  ON p.id = a.patient_id
       JOIN schedules s ON s.id = a.schedule_id
       JOIN doctors d   ON d.id = s.doctor_id
      WHERE a.id = ?'
);
$stmt->execute([$id]);
$me = $stmt->fetch();

if (!$me || ($user['role'] !== 'admin' && (int)$me['user_id'] !== (int)$user['id'])) {
    fail('Antrean tidak ditemukan.', 404);
}

$stmt = $db->prepare(
    "SELECT q.queue_number FROM queues q
       JOIN appointments a ON a.id = q.appointment_id
      WHERE a.schedule_id = ? AND q.status = 'called' AND a.status = 'booked'
      LIMIT 1"
);
$stmt->execute([$me['schedule_id']]);
$nowServing = $stmt->fetchColumn() ?: null;

$ahead = 0;
if ($me['status'] === 'waiting' && $me['appointment_status'] === 'booked') {
    $stmt = $db->prepare(
        "SELECT COUNT(*) FROM queues q
           JOIN appointments a ON a.id = q.appointment_id
          WHERE a.schedule_id = ? AND a.status = 'booked'
            AND q.status IN ('waiting','called') AND q.id < ?"
    );
    $stmt->execute([$me['schedule_id'], $me['queue_id']]);
    $ahead = (int)$stmt->fetchColumn();
}

ok([
    'appointment_id'     => (int)$me['appointment_id'],
    'queue_number'       => $me['queue_number'],
    'status'             => $me['status'],
    'appointment_status' => $me['appointment_status'],
    'now_serving'        => $nowServing,
    'people_ahead'       => $ahead,
    'doctor_name'        => $me['doctor_name'],
    'date'               => $me['date'],
    'time'               => substr($me['time'], 0, 5),
]);
