<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
session_start();

if (empty($_SESSION['autenticado']) || empty($_SESSION['estudiante'])) {
    http_response_code(401);
    echo json_encode(['autenticado' => false]);
    exit;
}

echo json_encode([
    'autenticado' => true,
    'estudiante' => $_SESSION['estudiante']
]);