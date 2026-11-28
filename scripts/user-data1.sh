#!/bin/bash
dnf install -y nginx
systemctl enable nginx
systemctl start nginx
cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Librería Tinta</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f3efe7;
            color: #292521;
            margin: 0;
        }
        header {
            background: #263a32;
            color: white;
            padding: 2rem;
            text-align: center;
        }
        main {
            max-width: 760px;
            margin: 2rem auto;
            padding: 2rem;
            background: white;
            border-radius: 12px;
            box-shadow: 0 3px 16px #0002;
        }
        h1 {
            margin: 0;
        }
        a {
            color: #315f4c;
        }
        footer {
            text-align: center;
            color: #555;
            padding: 1rem;
        }
    </style>
</head>
<body>
    <header>
        <h1>Librería Tinta</h1>
        <p>Libros para mirar el mundo de otra manera</p>
    </header>
    <main>
        <h2>Horario</h2>
        <p>Lunes a sábado, de 10:00 a 20:00</p>
        <h2>Dirección</h2>
        <p>Calle de la Luna, 12 — Madrid</p>
        <h2>Recomendación de la semana</h2>
        <p><strong>El infinito en un junco</strong>, de Irene Vallejo. Un viaje fascinante por la historia de los libros y las bibliotecas.</p>
        <p>Web desplegada en AWS para el proyecto de Iker Rabadán.</p>
    </main>
    <footer>Proyecto 1 · Nube</footer>
</body>
</html>
HTML
