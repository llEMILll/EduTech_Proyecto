/**
 
 * DESCRIPCIÓN: Consume los datos reales desde PHP/MySQL vía Fetch API
 *              y filtra/ordena dinámicamente en el DOM sin recargar la página.
 */

// Arreglo donde se guardan temporalmente las calificaciones recibidas del servidor.
let registroCalificaciones = [];

const inputBusqueda = document.getElementById("inputBusqueda");
const selectEstado  = document.getElementById("selectEstado");
const selectOrden   = document.getElementById("selectOrden");
const tbody         = document.getElementById("tbodyCalificaciones");

// 1. Cargar datos desde el backend PHP + MySQL
// Consulta las calificaciones del estudiante y prepara los datos para mostrarlos.
async function cargarCalificacionesDesdeMySQL() {
    try {
        const respuesta = await fetch("backend/controllers/api_calificaciones.php");
        const resultado = await respuesta.json();

        // Comprueba que el backend haya respondido correctamente.
        if (!resultado.exito) {
            throw new Error(resultado.mensaje || "Error al consultar MySQL");
        }

        // Convierte las notas y la asistencia a valores numéricos para poder ordenarlos.
        // Convertimos los tipos numéricos que llegan desde MySQL
        registroCalificaciones = resultado.datos.map((item) => ({
            codigo: item.codigo,
            materia: item.materia,
            p1: parseFloat(item.p1),
            p2: parseFloat(item.p2),
            final: parseFloat(item.final),
            asistencia: parseInt(item.asistencia, 10),
            estado: item.estado
        }));

        actualizarTablaCalificaciones();
    } catch (error) {
        tbody.innerHTML = `
            <tr>
                <td colspan="7" style="text-align:center; color:#B91C1C;">
                    Error al conectar con MySQL: ${error.message}. Verifica que Apache y MySQL estén activos en XAMPP.
                </td>
            </tr>
        `;
    }
}

// 2. Filtrar y ordenar en el DOM sin recargar la página
// Aplica los filtros seleccionados y vuelve a construir el contenido de la tabla.
function actualizarTablaCalificaciones() {
    const termino = inputBusqueda.value.trim().toLowerCase();
    const estadoFiltro = selectEstado.value;
    const criterioOrden = selectOrden.value;

    // Conserva solo las materias que coinciden con la búsqueda y el estado elegido.
    const filtradas = registroCalificaciones.filter((item) => {
        const coincideTexto =
            item.materia.toLowerCase().includes(termino) ||
            item.codigo.toLowerCase().includes(termino);

        const coincideEstado = estadoFiltro === "TODOS" || item.estado === estadoFiltro;
        return coincideTexto && coincideEstado;
    });

    // Ordena el resultado por nombre de materia o por nota final.
    filtradas.sort((a, b) => {
        if (criterioOrden === "materia-asc") return a.materia.localeCompare(b.materia);
        if (criterioOrden === "nota-desc") return b.final - a.final;
        if (criterioOrden === "nota-asc") return a.final - b.final;
        return 0;
    });

    // Limpia las filas anteriores antes de mostrar el nuevo resultado.
    tbody.innerHTML = "";

    if (filtradas.length === 0) {
        tbody.innerHTML = `
            <tr>
                <td colspan="7" style="text-align:center;">
                    No se encontraron asignaturas con los criterios seleccionados.
                </td>
            </tr>
        `;
        return;
    }

    // Crea una fila por cada materia y marca visualmente si está aprobada o reprobada.
    filtradas.forEach((item) => {
        const esAprobado = item.estado === "APROBADO";
        const fila = document.createElement("tr");

        fila.innerHTML = `
            <td><strong>${item.codigo}</strong></td>
            <td>${item.materia}</td>
            <td>${item.p1.toFixed(2)}</td>
            <td>${item.p2.toFixed(2)}</td>
            <td><strong>${item.final.toFixed(2)}</strong></td>
            <td>${item.asistencia}%</td>
            <td>
                <span class="badge ${esAprobado ? "badge-success" : "badge-danger"}">
                    ${item.estado}
                </span>
            </td>
        `;
        tbody.appendChild(fila);
    });
}

// Activa los filtros cuando el usuario cambia la búsqueda, el estado o el orden.
// Inicia la consulta de calificaciones al abrir la página.
document.addEventListener("DOMContentLoaded", () => {
    inputBusqueda.addEventListener("input", actualizarTablaCalificaciones);
    selectEstado.addEventListener("change", actualizarTablaCalificaciones);
    selectOrden.addEventListener("change", actualizarTablaCalificaciones);

    cargarCalificacionesDesdeMySQL();
});