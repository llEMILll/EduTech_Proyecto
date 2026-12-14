/**
 * ARCHIVO: web/assets/js/login.js
 * DESCRIPCIÓN: Envía las credenciales al backend PHP y redirige al dashboard.
 */

const formLogin = document.getElementById("formLogin");
const alertaLogin = document.getElementById("alertaLogin");

function mostrarErrorLogin(mensaje) {
    if (!alertaLogin) return;
    alertaLogin.textContent = mensaje;
    alertaLogin.style.display = "block";
}

if (formLogin) {
    formLogin.addEventListener("submit", async (evento) => {
        evento.preventDefault();
        if (alertaLogin) alertaLogin.style.display = "none";

        const correo = document.getElementById("correo").value.trim();
        const password = document.getElementById("password").value;

        try {
            const respuesta = await fetch("backend/controllers/login.php", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ correo, password })
            });

            const data = await respuesta.json();

            if (!respuesta.ok || !data.exito) {
                mostrarErrorLogin(data.mensaje || "No se pudo iniciar sesión.");
                return;
            }

            window.location.href = data.redirigir || "dashboard.html";
        } catch (error) {
            mostrarErrorLogin("Error de conexión con el servidor PHP.");
        }
    });
}