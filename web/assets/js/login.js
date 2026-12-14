/**
 * DESCRIPCIÓN: Envía las credenciales al backend PHP y redirige al dashboard.
 */

// Referencias al formulario y al espacio destinado a mostrar errores.
const formLogin = document.getElementById("formLogin");
const alertaLogin = document.getElementById("alertaLogin");

// Muestra el mensaje recibido cuando el servidor rechaza el acceso.
function mostrarErrorLogin(mensaje) {
    if (!alertaLogin) return;
    alertaLogin.textContent = mensaje;
    alertaLogin.style.display = "block";
}

// Captura el envío del formulario y realiza la validación mediante el backend.
if (formLogin) {
    formLogin.addEventListener("submit", async (evento) => {
        evento.preventDefault();
        if (alertaLogin) alertaLogin.style.display = "none";

        // Obtiene los datos ingresados y elimina espacios sobrantes del correo.
        const correo = document.getElementById("correo").value.trim();
        const password = document.getElementById("password").value;

        // Envía las credenciales en formato JSON al controlador de inicio de sesión.
        try {
            const respuesta = await fetch("backend/controllers/login.php", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ correo, password })
            });

            const data = await respuesta.json();

            // Si las credenciales no son válidas, presenta el mensaje del servidor.
            if (!respuesta.ok || !data.exito) {
                mostrarErrorLogin(data.mensaje || "No se pudo iniciar sesión.");
                return;
            }

            // Si el acceso fue correcto, abre el panel del estudiante.
            window.location.href = data.redirigir || "dashboard.html";
        } catch (error) {
            mostrarErrorLogin("Error de conexión con el servidor PHP.");
        }
    });
}