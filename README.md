# Proyecto 1 — Despliegue de una librería en AWS

**Alumno:** Iker Rabadán  
**Región:** `us-east-1` (Norte de Virginia)  
**Nivel realizado:** Básico  
**Estado:** recursos básicos configurados y web desplegada. La instancia está en ejecución mientras se realizan las capturas finales.

## 1. Arquitectura

```mermaid
flowchart LR
  Internet((Internet)) -->|HTTP :80| IGW[libreria-igw]
  IGW --> RT[libreria-rt-publica\n0.0.0.0/0 → IGW]
  RT --> SUB[libreria-publica\n10.0.1.0/24 · us-east-1a]
  SUB --> EC2[libreria-web\nAmazon Linux 2023 · t3.micro]
  EC2 --> SG[libreria-web-sg\nHTTP 80: público\nSSH 22: 95.23.45.6/32]
  VPC[libreria-vpc · 10.0.0.0/16] --- SUB
```

No se creó ninguna NAT Gateway. La subred pública tiene asignación automática de IPv4 pública y está asociada a una tabla con salida por el gateway de Internet.

## 2. Recursos creados

| Recurso | Nombre | Identificador / configuración |
|---|---|---|
| VPC | `libreria-vpc` | `vpc-06748f784a0c8e436` · `10.0.0.0/16` |
| Subred pública | `libreria-publica` | `subnet-07f6908631c69ad66` · `10.0.1.0/24` · `us-east-1a` |
| Gateway de Internet | `libreria-igw` | `igw-0bb6b92c9389b2cea` · adjunto a la VPC |
| Tabla de rutas | `libreria-rt-publica` | `rtb-056a8bffe401609b7` · ruta `0.0.0.0/0` al IGW y asociada a la subred |
| Grupo de seguridad | `libreria-web-sg` | HTTP TCP/80 desde `0.0.0.0/0`; SSH TCP/22 desde `95.23.45.6/32` |
| Instancia EC2 | `libreria-web` | `i-07440ce48b811ec17` · Amazon Linux 2023 · `t3.micro` · clave `vockey` |

Etiquetas de la instancia: `Proyecto=P1` y `Alumno=Iker Rabadán`.

## 3. Sitio web

La instancia ejecuta Nginx y muestra la página de **Librería Tinta**, con horario, dirección y recomendación de lectura. La página se cargó en una comprobación después de completar las verificaciones de la instancia (3/3). Para la captura, espera a que las comprobaciones estén correctas y recarga si el navegador agota el tiempo de espera:

- Horario: lunes a sábado, de 10:00 a 20:00.
- Dirección de ejemplo: Calle de la Luna, 12 — Madrid.
- Recomendación: *El infinito en un junco*, de Irene Vallejo.
- Dirección pública actual: `http://32.202.220.252/` (la IPv4 puede cambiar al detener y volver a iniciar la instancia).

La IP pública es dinámica; al volver a iniciar la instancia puede cambiar. La instancia está encendida para hacer la captura final. Deténla al terminar para evitar que siga generando coste.

## 4. Acceso y seguridad

El grupo `libreria-web-sg` permite HTTP por el puerto 80 desde cualquier IP para que la web sea pública. SSH por el puerto 22 queda limitado a la IP que AWS detectó durante la configuración (`95.23.45.6/32`). No se abrió SSH al mundo.

## 5. Coste orientativo

La consola mostró un precio bajo demanda de **0,0104 USD/h** para `t3.micro` Linux en `us-east-1`. A 730 horas mensuales, el cómputo equivale a aproximadamente **7,59 USD/mes** (`0,0104 × 730`). Es una estimación del cómputo, no una factura total: almacenamiento EBS, IPv4 pública, tráfico y condiciones de la cuenta pueden modificar el importe. La instancia está encendida para hacer la captura final; deténla al terminar para evitar que siga generando coste.

## 6. Capturas de pantalla

- img/01-vpc-subred.png — VPC y detalles de la subred pública.
- img/02-rutas.png — tabla de rutas y salida 0.0.0.0/0 al gateway de Internet.
- img/03-grupo-seguridad.png — reglas HTTP 80 y SSH 22, con sus orígenes.
- img/04-instancia-y-web.png — instancia en ejecución y página pública cargada.

## 7. Uso de IA

Se utilizó IA para preparar una guía paso a paso, además de redactar y actualizar este README.