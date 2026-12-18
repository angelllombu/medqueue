<?php
// Validasi bersama untuk create.php dan update.php
function readScheduleInput(array $in): array {
    $doctorId = (int)($in['doctor_id'] ?? 0);
    $date     = trim((string)($in['date'] ?? ''));
    $time     = substr(trim((string)($in['time'] ?? '')), 0, 5);
    $quota    = (int)($in['quota'] ?? 0);

    $d = DateTime::createFromFormat('Y-m-d', $date);
    if (!$d || $d->format('Y-m-d') !== $date) fail('Tanggal tidak valid (format YYYY-MM-DD).');
    if (!preg_match('/^([01]\d|2[0-3]):[0-5]\d$/', $time)) fail('Jam tidak valid (format HH:MM).');
    if ($quota < 1 || $quota > 100) fail('Kuota harus 1 sampai 100.');

    $cek = getDB()->prepare('SELECT id FROM doctors WHERE id = ?');
    $cek->execute([$doctorId]);
    if (!$cek->fetch()) fail('Dokter tidak ditemukan.', 404);

    return [$doctorId, $date, $time . ':00', $quota];
}
