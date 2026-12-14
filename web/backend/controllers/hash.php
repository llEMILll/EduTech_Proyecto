<?php
// Genera un hash de ejemplo para la contraseña indicada usando el algoritmo predeterminado de PHP.
echo password_hash('123456', PASSWORD_DEFAULT);