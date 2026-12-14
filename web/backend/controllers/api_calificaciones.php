<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
session_start();

if (empty($_SESSION['autenticado']) || empty($_SESSION['estudiante'])) {
    http_response_code(401);
    echo json_encode(['exito' => false, 'mensaje' => 'Sesión no iniciada.']);
    exit;
}

require_once __DIR__ . '/../models/Estudiante.php';

use EduTech\Models\Estudiante;

try {
    $datosSesion = $_SESSION['estudiante'];

    $estudiante = new Estudiante(
        (int)$datosSesion['id'],
        (string)$datosSesion['matricula'],
        (string)$datosSesion['nombres'],
        (string)$datosSesion['apellidos'],
        (string)$datosSesion['correo'],
        (string)$datosSesion['carrera']
    );

    $calificaciones = $estudiante->obtenerCalificaciones();

    echo json_encode([
        'exito' => true,
        'estudiante' => $estudiante->getNombres() . ' ' . $estudiante->getApellidos(),
        'datos' => $calificaciones
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'exito' => false,
        'mensaje' => $e->getMessage()
    ]);
}