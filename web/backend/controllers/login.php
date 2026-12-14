<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
session_start();

require_once __DIR__ . '/../config/ConexionBD.php';

use EduTech\Config\ConexionBD;

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['exito' => false, 'mensaje' => 'Método no permitido']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);
$correo = trim($input['correo'] ?? '');
$password = (string)($input['password'] ?? '');

if ($correo === '' || $password === '') {
    http_response_code(400);
    echo json_encode(['exito' => false, 'mensaje' => 'Ingresa tu correo y contraseña.']);
    exit;
}

try {
    $db = ConexionBD::obtenerConexion();
    $sql = "SELECT id_estudiante, matricula, nombres, apellidos, correo, carrera, clave_hash
            FROM estudiantes
            WHERE correo = :correo OR matricula = :matricula
            LIMIT 1";

    $stmt = $db->prepare($sql);
    $stmt->bindValue(':correo', $correo, PDO::PARAM_STR);
    $stmt->bindValue(':matricula', $correo, PDO::PARAM_STR);
    $stmt->execute();
    $usuario = $stmt->fetch();

    if (!$usuario || !password_verify($password, $usuario['clave_hash'])) {
        http_response_code(401);
        echo json_encode(['exito' => false, 'mensaje' => 'Credenciales incorrectas.']);
        exit;
    }

    session_regenerate_id(true);
    $_SESSION['autenticado'] = true;
    $_SESSION['estudiante'] = [
        'id'        => (int)$usuario['id_estudiante'],
        'matricula' => $usuario['matricula'],
        'nombres'   => $usuario['nombres'],
        'apellidos' => $usuario['apellidos'],
        'correo'    => $usuario['correo'],
        'carrera'   => $usuario['carrera']
    ];

    echo json_encode([
        'exito' => true,
        'mensaje' => 'Inicio de sesión exitoso.',
        'redirigir' => 'dashboard.html'
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['exito' => false, 'mensaje' => 'Error interno del servidor.']);
}