<?php
declare(strict_types=1);

namespace EduTech\Config;

use PDO;
use PDOException;

class ConexionBD {
    private static ?PDO $instancia = null;

    private function __construct() {}

    public static function obtenerConexion(): PDO {
        if (self::$instancia === null) {
            $host = '127.0.0.1';
            $db   = 'edutech_db';
            $user = 'root';
            $pass = '';
            $dsn  = "mysql:host={$host};dbname={$db};charset=utf8mb4";

            try {
                self::$instancia = new PDO($dsn, $user, $pass, [
                    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                    PDO::ATTR_EMULATE_PREPARES   => false,
                ]);
            } catch (PDOException $e) {
                throw new PDOException("Error de conexión a MySQL: " . $e->getMessage());
            }
        }
        return self::$instancia;
    }
}