<?php
require_once __DIR__ . '/../helpers/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Gunakan method POST.', 405);
$user = requirePatient();
$patient = getPatientForUser((int)$user['id']);
if (!$patient) {
    fail(
        'Data pasien tidak ditemukan. Debug user_id=' . (int)$user['id'],
        404
    );
}

$scheduleId = (int)(getInput()['schedule_id'] ?? 0);
if ($scheduleId <= 0) fail('schedule_id wajib diisi.');

$db = getDB();
$db->beginTransaction();

// FOR UPDATE mengunci jadwal, jadi dua booking bersamaan diproses bergantian
$stmt = $db->prepare('SELECT id, doctor_id, date, time, quota FROM schedules WHERE id = ? FOR UPDATE');
$stmt->execute([$scheduleId]);
$schedule = $stmt->fetch();

function batal(PDO $db, string $pesan, int $kode = 409): void {
    $db->rollBack();
    fail($pesan, $kode);
}

if (!$schedule) batal($db, 'Jadwal tidak ditemukan.', 404);
if ($schedule['date'] < date('Y-m-d')) batal($db, 'Tanggal jadwal sudah lewat.');

$stmt = $db->prepare("SELECT COUNT(*) FROM appointments WHERE schedule_id = ? AND patient_id = ? AND status <> 'cancelled'");
$stmt->execute([$scheduleId, $patient['id']]);
if ((int)$stmt->fetchColumn() > 0) batal($db, 'Kamu sudah booking jadwal ini.');

$stmt = $db->prepare("SELECT COUNT(*) FROM appointments WHERE schedule_id = ? AND status <> 'cancelled'");
$stmt->execute([$scheduleId]);
if ((int)$stmt->fetchColumn() >= (int)$schedule['quota']) batal($db, 'Kuota jadwal ini sudah penuh.');

// Nomor dihitung dari semua antrean (termasuk yang batal) supaya tidak kembar
$stmt = $db->prepare('SELECT COUNT(*) FROM queues q JOIN appointments a ON a.id = q.appointment_id WHERE a.schedule_id = ?');
$stmt->execute([$scheduleId]);
$queueNumber = sprintf('A%03d', (int)$stmt->fetchColumn() + 1);

$db->prepare("INSERT INTO appointments (patient_id, schedule_id, status) VALUES (?, ?, 'booked')")
   ->execute([$patient['id'], $scheduleId]);
$appointmentId = (int)$db->lastInsertId();

$db->prepare("INSERT INTO queues (appointment_id, queue_number, status) VALUES (?, ?, 'waiting')")
   ->execute([$appointmentId, $queueNumber]);

$stmt = $db->prepare('SELECT name FROM doctors WHERE id = ?');
$stmt->execute([$schedule['doctor_id']]);
$doctorName = $stmt->fetchColumn();

$db->commit();

ok([
    'appointment_id' => $appointmentId,
    'queue_number'   => $queueNumber,
    'status'         => 'booked',
    'doctor_name'    => $doctorName,
    'date'           => $schedule['date'],
    'time'           => substr($schedule['time'], 0, 5),
], 'Booking berhasil.');
