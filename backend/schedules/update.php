<?php
require_once __DIR__ . '/../helpers/auth.php';
require_once __DIR__ . '/validate.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
requireAdmin();

$in = getInput();
$id = (int)($in['id'] ?? 0);
[$doctorId, $date, $time, $quota] = readScheduleInput($in);

$db = getDB();
$stmt = $db->prepare('SELECT doctor_id, date, time FROM schedules WHERE id = ?');
$stmt->execute([$id]);
$old = $stmt->fetch();
if (!$old) fail('Jadwal tidak ditemukan.', 404);

$stmt = $db->prepare("SELECT COUNT(*) FROM appointments WHERE schedule_id = ? AND status <> 'cancelled'");
$stmt->execute([$id]);
$terisi = (int)$stmt->fetchColumn();

$pindah = (int)$old['doctor_id'] !== $doctorId || $old['date'] !== $date || $old['time'] !== $time;
if ($pindah && $terisi > 0) fail('Sudah ada booking. Yang boleh diubah hanya kuota.', 409);
if ($pindah && $date < date('Y-m-d')) fail('Tanggal sudah lewat.');
if ($quota < $terisi) fail("Kuota tidak boleh kurang dari jumlah booking ($terisi).", 409);

$cek = $db->prepare('SELECT id FROM schedules WHERE doctor_id = ? AND date = ? AND time = ? AND id <> ?');
$cek->execute([$doctorId, $date, $time, $id]);
if ($cek->fetch()) fail('Jadwal dokter pada tanggal dan jam itu sudah ada.', 409);

$db->prepare('UPDATE schedules SET doctor_id = ?, date = ?, time = ?, quota = ? WHERE id = ?')
   ->execute([$doctorId, $date, $time, $quota, $id]);

ok(['id' => $id], 'Jadwal berhasil diperbarui.');
