<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
$user = requireLogin();

$where = [];
$params = [];

if ($user['role'] === 'admin') {
    // Admin boleh memfilter
    if (!empty($_GET['date']))       { $where[] = 's.date = ?';       $params[] = $_GET['date']; }
    if (!empty($_GET['doctor_id']))  { $where[] = 's.doctor_id = ?';  $params[] = (int)$_GET['doctor_id']; }
    if (!empty($_GET['patient_id'])) { $where[] = 'a.patient_id = ?'; $params[] = (int)$_GET['patient_id']; }
} else {
    // Pasien SELALU dibatasi ke miliknya, apa pun parameternya
    $where[] = 'p.user_id = ?';
    $params[] = $user['id'];
}

$sql = 'SELECT a.id, a.schedule_id, a.status, p.name AS patient_name,
               d.name AS doctor_name, d.specialization, s.date, s.time,
               q.queue_number, q.status AS queue_status
          FROM appointments a
          JOIN patients p  ON p.id = a.patient_id
          JOIN schedules s ON s.id = a.schedule_id
          JOIN doctors d   ON d.id = s.doctor_id
          LEFT JOIN queues q ON q.appointment_id = a.id';
if ($where) $sql .= ' WHERE ' . implode(' AND ', $where);
$sql .= ' ORDER BY s.date DESC, s.time, q.id';

$stmt = getDB()->prepare($sql);
$stmt->execute($params);

$rows = $stmt->fetchAll();
foreach ($rows as &$r) $r['time'] = substr($r['time'], 0, 5);
unset($r);

ok($rows);
