# Proyecto 1 — Despliegue de una librería en AWS

**Alumno:** Iker Rabadán  
**Región:** `us-east-1` (Norte de Virginia)  
**Niveles configurados:** básico y medio  
**Última actualización:** 28/11/2026

## 1. Arquitectura

```mermaid
flowchart LR
  Internet((Internet)) -->|HTTP :80| IGW[libreria-igw]
  IGW --> RT[libreria-rt-publica\n0.0.0.0/0 → IGW]
  RT --> SUB[libreria-publica\n10.0.1.0/24 · us-east-1a]
  SUB --> EC1[libreria-web\n10.0.1.172 · t3.micro]
  SUB --> EC2[libreria-web-2\n10.0.1.211 · t3.micro]
  EC1 --> SG[libreria-web-sg\nHTTP 80 público\nSSH 22 IP alumno/32]
  EC2 --> SG
  VPC[libreria-vpc · 10.0.0.0/16\nResolución DNS y nombres de host activados] --- SUB
  VPC --- PHZ[Route 53 · zona privada libreria.lab]
  PHZ --> DNS[web.libreria.lab · A ponderado]
  DNS -->|Peso 80| EC1
  DNS -->|Peso 20| EC2
```

La subred pública tiene asignación automática de IPv4 pública y una ruta de salida por el gateway de Internet. No se creó una NAT Gateway. La zona de Route 53 es privada y está asociada a `libreria-vpc`.

## 2. Recursos

| Recurso | Nombre | Identificador / configuración |
|---|---|---|
| VPC | `libreria-vpc` | `vpc-06748f784a0c8e436` · `10.0.0.0/16` |
| Ajustes DNS de VPC | — | Resolución DNS habilitada; nombres de host DNS habilitados |
| Subred pública | `libreria-publica` | `subnet-07f6908631c69ad66` · `10.0.1.0/24` · `us-east-1a` |
| Gateway de Internet | `libreria-igw` | `igw-0bb6b92c9389b2cea` · adjunto a la VPC |
| Tabla de rutas | `libreria-rt-publica` | `rtb-056a8bffe401609b7` · ruta `0.0.0.0/0` al IGW |
| Grupo de seguridad | `libreria-web-sg` | `sg-0461d846a97a551b1` · HTTP TCP/80 desde `0.0.0.0/0`; SSH TCP/22 desde `95.23.45.6/32` |
| EC2 1 | `libreria-web` | `i-07440ce48b811ec17` · Amazon Linux 2023 · `t3.micro` · privada `10.0.1.172` |
| EC2 2 | `libreria-web-2` | `i-080bfb499eb3ee25f` · Amazon Linux 2023 · `t3.micro` · privada `10.0.1.211` |
| Zona alojada privada | `libreria.lab` | Route 53 · ID `Z089865930F4R2OKRYAHQ` · asociada a `libreria-vpc` |
| Registro DNS | `web.libreria.lab` | Tipo `A`, ponderado: servidor 1 peso `80`, servidor 2 peso `20`, TTL `300` s |

Etiquetas configuradas en las instancias: `Proyecto=P1` y `Alumno=Iker Rabadán`.

## 3. Sitios web

Las dos instancias ejecutan Nginx y muestran versiones diferenciadas de **Librería Tinta**. La primera incluye la recomendación *El infinito en un junco*, de Irene Vallejo. La segunda muestra “Versión 2 · Servidor 2” y recomienda *La biblioteca de la medianoche*, de Matt Haig.

Direcciones públicas observadas durante la comprobación (pueden cambiar al detener y volver a iniciar las instancias):

- Servidor 1: `http://3.237.234.52/`
- Servidor 2: `http://44.193.3.165/`

Para resolver `web.libreria.lab` hay que hacer la consulta desde una instancia dentro de la VPC. El nombre pertenece a una zona privada y no está pensado para resolverse desde un navegador externo.

## 4. Pruebas realizadas desde la VPC

Desde una sesión EC2 Instance Connect en `libreria-web` (`10.0.1.172`):

- `getent ahostsv4 web.libreria.lab` resolvió `web.libreria.lab` a `10.0.1.172`.
- `curl -sSI --max-time 5 http://web.libreria.lab/` devolvió `HTTP/1.1 200 OK`.
- `curl` directo a `10.0.1.172` mostró `<title>Librería Tinta</title>`.
- `curl` directo a `10.0.1.211` mostró `<title>Librería Tinta — Servidor 2</title>`.
- Se hicieron 20 consultas seguidas con `dig +short web.libreria.lab`; las 20 devolvieron `10.0.1.172`. El resolvedor puede conservar la respuesta en caché durante el TTL de 300 segundos, así que esa prueba confirma la resolución, pero no mide estadísticamente el reparto 80/20. Los dos registros ponderados sí están creados en Route 53 con sus pesos correctos.

Para repetir la comprobación en una sesión dentro de la VPC:

```bash
getent ahostsv4 web.libreria.lab
curl -I --max-time 5 http://web.libreria.lab/
for i in $(seq 1 20); do dig +short web.libreria.lab; done
```

## 5. Acceso y seguridad

El grupo `libreria-web-sg` permite HTTP por el puerto 80 desde cualquier IP para publicar los sitios y SSH por el puerto 22 únicamente desde la IP del alumno (`95.23.45.6/32`). Para realizar la comprobación desde EC2 Instance Connect se añadió temporalmente el prefijo de servicio `com.amazonaws.us-east-1.ec2-instance-connect`; después se retiró. La regla temporal ya no aparece en el grupo de seguridad.

## 6. Estimación mensual orientativa

En el asistente de lanzamiento, AWS mostró `0,0104 USD/h` para una instancia Linux `t3.micro` en `us-east-1`. Para dos instancias funcionando 730 horas al mes:

`2 × 0,0104 × 730 = 15,18 USD/mes` de cómputo estimado.

Esta cifra no suma el almacenamiento EBS, las direcciones IPv4 públicas, la zona alojada privada de Route 53 ni el tráfico. Introduce dos instancias `t3.micro` 24/7 y una zona privada en AWS Pricing Calculator para ver el total estimado con los precios de la región y las condiciones de la cuenta.

## 7. Capturas de pantalla

Capturas ya guardadas para el nivel básico:

- `img/Nivel_1/01_vpc-subred.png` — VPC y subred.
- `img/Nivel_1/02-rutas.png` — rutas y salida al gateway de Internet.
- `img/Nivel_1/03-grupo-seguridad.png` — reglas HTTP y SSH.
- `img/Nivel_1/libreria-web.png` — instancia y sitio básico.

Capturas que faltan añadir para documentar visualmente el nivel medio:

- `img/Nivel_2/05-vpc-dns.png` — resolución DNS y nombres de host activados en la VPC.
- `img/Nivel_2/06-zona-privada.png` — zona privada `libreria.lab` asociada a la VPC.
- `img/Nivel_2/07-registros-ponderados.png` — `web.libreria.lab`, pesos 80 y 20, y las dos IP privadas.
- `img/Nivel_2/08-pruebas-dns.png` — salida de `dig`/`nslookup` y `curl` desde dentro de la VPC.

## 8. Uso de IA

Se utilizó IA para preparar una guía paso a paso y redactar/actualizar este README.
