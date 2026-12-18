<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Gunakan method GET.', 405);
requireLogin();

$specialization = trim($_GET['specialization'] ?? '');
$db = getDB();

if ($specialization !== '') {
    $stmt = $db->prepare(
        'SELECT id, name, specialization FROM doctors WHERE specialization = ? ORDER BY name'
    );
    $stmt->execute([$specialization]);
} else {
    $stmt = $db->query(
        'SELECT id, name, specialization FROM doctors ORDER BY name'
    );
}

ok($stmt->fetchAll());
