/**
 * ARCHIVO: web/assets/js/auth.js
 * DESCRIPCIÓN: Verifica sesión activa y gestiona el cierre de sesión.
 */

async function verificarSesion() {
    try {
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

        const spanUsuario = document.getElementById("nombreUsuarioActivo");
        if (spanUsuario && data.estudiante) {
            spanUsuario.textContent = `${data.estudiante.nombres} ${data.estudiante.apellidos}`;
        }
    } catch (error) {
        window.location.replace("index.html");
    }
}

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

document.addEventListener("DOMContentLoaded", () => {
    verificarSesion();

    const btnLogout = document.getElementById("btnLogout");
    if (btnLogout) {
        btnLogout.addEventListener("click", cerrarSesion);
    }
});