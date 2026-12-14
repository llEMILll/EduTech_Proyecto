/**
 * DESCRIPCIÓN: Verifica sesión activa y gestiona el cierre de sesión.
 */

// Comprueba que el usuario siga autenticado antes de mostrar las páginas privadas.
async function verificarSesion() {
    try {
        // Consulta al backend el estado actual de la sesión.
        const respuesta = await fetch("backend/controllers/estado_sesion.php", {
            credentials: "same-origin"
        });
        if (!respuesta.ok) {
            window.location.replace("index.html");
            return;
        }

        const data = await respuesta.json();
        if (!data.autenticado) {
            window.location.replace("index.html");
            return;
        }

        // Coloca el nombre del estudiante en la barra de navegación.
        const spanUsuario = document.getElementById("nombreUsuarioActivo");
        if (spanUsuario && data.estudiante) {
            spanUsuario.textContent = `${data.estudiante.nombres} ${data.estudiante.apellidos}`;
        }
    } catch (error) {
        window.location.replace("index.html");
    }
}

// Envía la solicitud para cerrar la sesión y regresar a la página de acceso.
async function cerrarSesion(evento) {
    evento.preventDefault();
    try {
        const respuesta = await fetch("backend/controllers/logout.php", {
            method: "POST",
            credentials: "same-origin"
        });
        const data = await respuesta.json();
        window.location.replace(data.redirigir || "index.html");
    } catch (error) {
        window.location.replace("index.html");
    }
}

// Al cargar la página, verifica la sesión y conecta el botón de salida.
document.addEventListener("DOMContentLoaded", () => {
    verificarSesion();

    const btnLogout = document.getElementById("btnLogout");
    if (btnLogout) {
        btnLogout.addEventListener("click", cerrarSesion);
    }
});