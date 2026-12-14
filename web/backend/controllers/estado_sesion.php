<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
// Recupera la sesión activa del navegador.
session_start();

// Informa que no hay una sesión válida cuando faltan los datos de autenticación.
if (empty($_SESSION['autenticado']) || empty($_SESSION['estudiante'])) {
    http_response_code(401);
    // Devuelve al frontend el estado de autenticación y los datos del estudiante.
echo json_encode(['autenticado' => false]);
    exit;
}

echo json_encode([
    'autenticado' => true,
    'estudiante' => $_SESSION['estudiante']
]);