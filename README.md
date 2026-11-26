# ⚔️ Terrafin - Crystals of Overworld

**JRPG 2D por turnos al estilo Final Fantasy · jugable en el navegador y en el móvil**

**Ciclo:** Desarrollo de Aplicaciones Multiplataforma (DAM)
**Alumno/a:** [NOMBRE Y APELLIDOS]
**Curso:** 2026/2027 · *Versión preliminar del README (entrega 1)*

---

## 📑 Índice
1. [Introducción](#1-introducción)
2. [Funcionalidades y tecnologías](#2-funcionalidades-y-tecnologías)
3. [Guía de instalación](#3-guía-de-instalación)
4. [Guía de uso](#4-guía-de-uso)
5. [Documentación](#5-documentación)
6. [Diseño de la interfaz (Figma)](#6-diseño-de-la-interfaz-figma)
7. [Conclusión](#7-conclusión)
8. [Contribuciones, agradecimientos y referencias](#8-contribuciones-agradecimientos-y-referencias)
9. [Licencia](#9-licencia)
10. [Contacto](#10-contacto)

---

## 1. Introducción

### Descripción
*Terrafin - Crystals of Overworld* es un videojuego de rol 2D por turnos inspirado en los JRPG clásicos de la saga Final Fantasy. El jugador crea hasta tres personajes con distintas clases, explora aldeas, bosques y mazmorras, combate contra enemigos, completa misiones, gestiona su inventario y guarda su progreso en la nube. Todo el argumento, nombres, personajes y arte son originales.

### Justificación
Un videojuego integra casi todo lo aprendido en el ciclo: programación orientada a objetos, bases de datos relacionales, desarrollo de servicios back-end con autenticación, interfaces de usuario, despliegue y trabajo con control de versiones. Además, el género JRPG por turnos se adapta bien a la web y a pantallas táctiles.

### Objetivos
- Diseñar una base de datos consistente con índices, funciones, procedimientos y triggers.
- Desarrollar una API REST con framework, autenticación (JWT) y autorización por roles.
- Crear un cliente de juego 2D multiplataforma (escritorio y móvil) con controles táctiles.
- Desplegar el proyecto con un enlace público y código QR.
- Aplicar buenas prácticas: control de versiones, metodología Kanban y documentación.

### Motivación
Los JRPG son el género con el que descubrí la afición por los videojuegos; construir uno propio permite combinar esa pasión con los conocimientos técnicos del ciclo.

---

## 2. Funcionalidades y tecnologías

### Funcionalidades
- Registro, inicio de sesión y roles (`ADMIN`, `PLAYER`).
- Creación de hasta 3 personajes por cuenta (Guerrero, Hechicero, Clérigo, Pícaro, Lancero).
- Exploración de 5 zonas con mapas de tiles y encuentros aleatorios.
- Combate por turnos: ataque, habilidades, objetos y huida.
- Experiencia, subida de nivel y crecimiento de estadísticas por clase.
- Inventario, equipamiento y tienda.
- Misiones con recompensas.
- Guardado y carga de partida (3 ranuras).
- Logros y ranking de jugadores.
- Panel de administración básico.

### Tecnologías
| Capa | Tecnología |
|---|---|
| Cliente (juego) | Godot 4 (GDScript), exportado a Web (HTML5) |
| Mapas | TileMap / TileSet de Godot |
| Back-end | Node.js + Express (API REST), JWT, bcrypt |
| Base de datos | MySQL 8 |
| Pruebas | Jest + Supertest |
| Diseño | Figma |
| Control de versiones | Git + GitHub |
| Planificación | Kanban (Trello, tablero público) |
| Despliegue | Netlify (cliente), Render (API), servicio MySQL en la nube |

---

## 3. Guía de instalación

### Requisitos
Godot 4.x, Node.js 20+, MySQL 8.0.16+ y Git.

### Pasos
```bash
# 1. Clonar el repositorio
git clone https://github.com/Thedarick/Terrafin.git
cd Terrafin

# 2. Crear la base de datos (en este orden)
mysql -u root -p < database/01_schema.sql
mysql -u root -p < database/02_routines_triggers.sql
mysql -u root -p < database/03_seed.sql

# 3. Back-end (disponible a partir de la entrega 2)
cd backend && cp .env.example .env   # configurar DB_*, JWT_SECRET
npm install && npm run dev

# 4. Cliente (disponible a partir de la entrega 2)
# Abrir la carpeta client/ con Godot 4.x y pulsar F5 para ejecutar
```

> Estado actual (entrega 1): están disponibles la documentación y **todo lo relacionado con la base de datos**. Back-end y cliente se incorporarán en las siguientes entregas.

---

## 4. Guía de uso
1. Abre el enlace del juego (o escanea el QR): `[ENLACE_DESPLIEGUE]`.
2. Regístrate o usa una cuenta de prueba: `lunaria` / `Player123!` (administrador: `admin` / `Admin123!`).
3. Crea un personaje y elige su clase.
4. Muévete con las flechas/WASD o el joystick táctil; interactúa con `E`/botón A.
5. En combate elige *Atacar*, *Habilidad*, *Objeto* o *Huir*.
6. Guarda la partida desde el menú.

---

## 5. Documentación
- Documento de entrega (PDF): `docs/Entrega1_Terrafin.pdf`
- Modelo de datos: `database/er_diagram.png` y scripts en `database/`
- Enlace al tablero Kanban: `[ENLACE_KANBAN]`

## 6. Diseño de la interfaz (Figma)
`[ENLACE_FIGMA]`

---

## 7. Conclusión
*(Se completará al finalizar el proyecto.)*

## 8. Contribuciones, agradecimientos y referencias
- Proyecto individual. Agradecimientos al profesorado del ciclo DAM.
- Documentación de [Godot](https://docs.godotengine.org/), [Express](https://expressjs.com/) y [MySQL](https://dev.mysql.com/doc/).
- Los recursos gráficos y sonoros de terceros se citarán con su licencia.

## 9. Licencia
Código distribuido bajo licencia **MIT**. Los recursos de terceros mantienen sus licencias originales.

## 10. Contacto
[NOMBRE Y APELLIDOS] · [correo@ejemplo.com] · [LinkedIn] · GitHub: [Thedarick](https://github.com/Thedarick)
