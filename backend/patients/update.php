<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

$in = getInput();
$id = (int)($in['id'] ?? 0);
$name = trim($in['name'] ?? '');
$phone = trim($in['phone'] ?? '');

if ($name === '') fail('Nama wajib diisi.');
if ($phone !== '' && !preg_match('/^\+?[0-9]{8,15}$/', $phone)) fail('Nomor HP tidak valid (8-15 angka).');

$db = getDB();
$stmt = $db->prepare('SELECT user_id FROM patients WHERE id = ?');
$stmt->execute([$id]);
$patient = $stmt->fetch();
if (!$patient) fail('Pasien tidak ditemukan.', 404);

$db->beginTransaction();
$db->prepare('UPDATE patients SET name = ?, phone = ? WHERE id = ?')
   ->execute([$name, $phone !== '' ? $phone : null, $id]);
if ($patient['user_id']) {
    $db->prepare('UPDATE users SET name = ? WHERE id = ?')->execute([$name, $patient['user_id']]);
}
$db->commit();

ok(['id' => $id], 'Data pasien diperbarui.');
