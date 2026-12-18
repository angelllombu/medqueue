<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
requireAdmin();

$search = trim($_GET['search'] ?? '');
$like = '%' . $search . '%';

$stmt = getDB()->prepare(
    'SELECT p.id, p.user_id, p.name, p.phone,
            (SELECT COUNT(*) FROM appointments a WHERE a.patient_id = p.id) AS total_visits
       FROM patients p
      WHERE p.name LIKE ? OR p.phone LIKE ?
      ORDER BY p.name'
);
$stmt->execute([$like, $like]);
ok($stmt->fetchAll());
