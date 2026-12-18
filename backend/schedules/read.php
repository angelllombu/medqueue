<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
requireLogin();

$date = trim($_GET['date'] ?? '');

// Tanpa ?date= : semua jadwal mulai hari ini (untuk kalender)
$where = $date !== '' ? 's.date = ?' : 's.date >= ?';
$param = $date !== '' ? $date : getDB()->query('SELECT CURDATE()')->fetchColumn();

$stmt = getDB()->prepare(
    "SELECT s.id, s.doctor_id, d.name AS doctor_name, d.specialization,
            s.date, s.time, s.quota,
            (SELECT COUNT(*) FROM appointments a
              WHERE a.schedule_id = s.id AND a.status <> 'cancelled') AS terisi
       FROM schedules s
       JOIN doctors d ON d.id = s.doctor_id
      WHERE $where
      ORDER BY s.date, s.time"
);
$stmt->execute([$param]);

$rows = [];
foreach ($stmt->fetchAll() as $r) {
    $r['remaining'] = max(0, (int)$r['quota'] - (int)$r['terisi']);
    $r['time'] = substr($r['time'], 0, 5);
    unset($r['terisi']);
    $rows[] = $r;
}
ok($rows);
