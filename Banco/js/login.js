// Login: mostrar/ocultar contraseña y animación de "cargando" al enviar.
(function () {
    "use strict";

    var form = document.getElementById("form1");
    var clave = document.getElementById("txtcontrasena");
    var verClave = document.getElementById("btnVerClave");
    var boton = document.getElementById("btnIngresar");

    if (verClave && clave) {
        verClave.addEventListener("click", function () {
            var mostrar = clave.type === "password";
            clave.type = mostrar ? "text" : "password";
            verClave.setAttribute("aria-pressed", mostrar ? "true" : "false");
            verClave.setAttribute("aria-label", mostrar ? "Ocultar contraseña" : "Mostrar contraseña");
            clave.focus();
        });
    }

    if (form && boton) {
        form.addEventListener("submit", function () {
            // No se deshabilita el botón: ASP.NET necesita recibirlo para disparar el clic
            boton.classList.add("cargando");
            boton.value = "Ingresando…";
        });
    }

    // Al volver a escribir, se quita la animación de error
    if (form) {
        form.addEventListener("input", function () {
            form.classList.remove("con-error");
        });
    }
})();
