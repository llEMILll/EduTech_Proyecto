<?php
declare(strict_types=1);

namespace EduTech\Models;

require_once __DIR__ . '/../config/ConexionBD.php';

use EduTech\Config\ConexionBD;
use PDO;
use InvalidArgumentException;

class Estudiante {
    private int $idEstudiante;
    private string $matricula;
    private string $nombres;
    private string $apellidos;
    private string $correo;
    private string $carrera;
    private PDO $db;

    public function __construct(
        int $idEstudiante,
        string $matricula,
        string $nombres,
        string $apellidos,
        string $correo,
        string $carrera,
        ?PDO $db = null
    ) {
        $this->idEstudiante = $idEstudiante;
        $this->setMatricula($matricula);
        $this->setNombres($nombres);
        $this->setApellidos($apellidos);
        $this->setCorreo($correo);
        $this->setCarrera($carrera);
        $this->db = $db ?? ConexionBD::obtenerConexion();
    }

    public function getIdEstudiante(): int {
        return $this->idEstudiante;
    }

    public function setIdEstudiante(int $idEstudiante): void {
        $this->idEstudiante = $idEstudiante;
    }

    public function getMatricula(): string {
        return $this->matricula;
    }

    public function setMatricula(string $matricula): void {
        $this->matricula = trim($matricula);
    }

    public function getNombres(): string {
        return $this->nombres;
    }

    public function setNombres(string $nombres): void {
        $this->nombres = trim($nombres);
    }

    public function getApellidos(): string {
        return $this->apellidos;
    }

    public function setApellidos(string $apellidos): void {
        $this->apellidos = trim($apellidos);
    }

    public function getCorreo(): string {
        return $this->correo;
    }

    public function setCorreo(string $correo): void {
        if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
            throw new InvalidArgumentException("El correo institucional proporcionado no es válido.");
        }
        $this->correo = $correo;
    }

    public function getCarrera(): string {
        return $this->carrera;
    }

    public function setCarrera(string $carrera): void {
        $this->carrera = trim($carrera);
    }

    /**
     * Retorna el historial de calificaciones del estudiante desde MySQL.
     */
    public function obtenerCalificaciones(): array {
        $sql = "SELECT 
                   c.codigo_curso AS codigo,
                    c.nombre_curso AS materia,
                    c.periodo_academico,
                    cal.nota_parcial1 AS p1,
                    cal.nota_parcial2 AS p2,
                    cal.nota_final AS final,
                    cal.asistencia,
                    cal.estado
                FROM matriculas m
                INNER JOIN cursos c ON m.id_curso = c.id_curso
                INNER JOIN calificaciones cal ON m.id_matricula = cal.id_matricula
                WHERE m.id_estudiante = :id_estudiante
                ORDER BY c.nombre_curso ASC";

        $stmt = $this->db->prepare($sql);
        $stmt->bindValue(':id_estudiante', $this->idEstudiante, PDO::PARAM_INT);
        $stmt->execute();

        return $stmt->fetchAll();
    }
}