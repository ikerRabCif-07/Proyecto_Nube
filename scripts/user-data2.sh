#!/bin/bash
dnf install -y nginx
systemctl enable --now nginx
cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Librería Tinta — Servidor 2</title>
  <style>
    body { font-family: Arial, sans-serif; background: #eaf1f5; color: #24313a; margin: 0; }
    header { background: #244b63; color: white; padding: 2rem; text-align: center; }
    main { max-width: 760px; margin: 2rem auto; padding: 2rem; background: white; border-radius: 12px; box-shadow: 0 3px 16px #0002; }
    .badge { display: inline-block; background: #d8edf8; color: #174862; padding: .5rem .8rem; border-radius: 20px; font-weight: bold; }
    footer { text-align: center; color: #555; padding: 1rem; }
  </style>
</head>
<body>
  <header>
    <h1>Librería Tinta</h1>
    <p>Libros para mirar el mundo de otra manera</p>
    <p class="badge">Versión 2 · Servidor 2</p>
  </header>
  <main>
    <h2>Horario</h2><p>Lunes a sábado, de 10:00 a 20:00</p>
    <h2>Dirección</h2><p>Calle de la Luna, 12 — Madrid</p>
    <h2>Recomendación de esta versión</h2>
    <p><strong>La biblioteca de la medianoche</strong>, de Matt Haig. Una historia sobre las posibilidades que caben en una vida.</p>
    <p>Esta respuesta procede del servidor 2 de Librería Tinta.</p>
  </main>
  <footer>Proyecto 1 · Nube · Versión 2</footer>
</body>
</html>
HTML
