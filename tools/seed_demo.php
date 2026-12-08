<?php
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}
require_once __DIR__ . '/../config/db.php';
$password = trim(stream_get_contents(STDIN));
if (strlen($password) < 16) {
    fwrite(STDERR, "Provide a demo password of at least 16 characters on standard input.\n");
    exit(1);
}
if (!preg_match('/_demo$/', DB_NAME)) {
    fwrite(STDERR, "Use a dedicated database ending in _demo.\n");
    exit(1);
}
$conn->begin_transaction();
try {
    $accounts = [[1, 'student'], [2, 'staff'], [3, 'doctor'], [4, 'counsellor'],
                 [5, 'reception'], [6, 'admin']];
    $insert = $conn->prepare('INSERT INTO users(email,password_hash,role_id) VALUES (?,?,?)');
    foreach ($accounts as [$role, $name]) {
        $email = $name . '@example.invalid';
        $hash = password_hash($password, PASSWORD_DEFAULT);
        $insert->bind_param('ssi', $email, $hash, $role);
        $insert->execute();
        $id = $conn->insert_id;
        if ($role <= 2) {
            $label = $role === 1 ? 'Demo Student' : 'Demo Staff Member';
            $profile = $conn->prepare("INSERT INTO patient_profiles(user_id,full_name,date_of_birth,phone) VALUES (?,?,'2002-01-15','000-000-0000')");
            $profile->bind_param('is', $id, $label);
            $profile->execute();
        }
        if ($role === 3 || $role === 4) {
            $label = $role === 3 ? 'Demo Doctor' : 'Demo Counsellor';
            $type = $role === 3 ? 'MEDICAL' : 'MENTAL_HEALTH';
            $license = 'DEMO-' . $role;
            $profile = $conn->prepare("INSERT INTO healthcare_providers(user_id,full_name,specialization,license_number,consultation_type) VALUES (?,?,'Demonstration only',?,?)");
            $profile->bind_param('isss', $id, $label, $license, $type);
            $profile->execute();
            $provider = $conn->insert_id;
            $schedule = $conn->prepare("INSERT INTO provider_schedules(provider_id,day_of_week,start_time,end_time) VALUES (?,?,'09:00:00','12:00:00')");
            for ($day=1; $day<=7; $day++) {
                $schedule->bind_param('ii', $provider, $day);
                $schedule->execute();
            }
        }
    }
    $conn->commit();
    echo "Six fictional accounts and fourteen provider schedules created.\n";
} catch (Throwable $error) {
    $conn->rollback();
    fwrite(STDERR, "Demo seed failed. Use a freshly initialized demo database.\n");
    exit(1);
}
