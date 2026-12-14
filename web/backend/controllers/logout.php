<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
// Recupera la sesión que se va a cerrar.
session_start();

// Vacía los datos guardados en la sesión.
$_SESSION = [];

// Elimina también la cookie de sesión almacenada en el navegador.
if (ini_get('session.use_cookies')) {
    $params = session_get_cookie_params();
    setcookie(
        session_name(),
        '',
        time() - 42000,
        $params['path'],
        $params['domain'],
        $params['secure'],
        $params['httponly']
    );
}

// Destruye la sesión en el servidor.
session_destroy();

// Confirma el cierre y señala la página a la que debe regresar el usuario.
echo json_encode([
    'exito' => true,
    'redirigir' => 'index.html'
]);