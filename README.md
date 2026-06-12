# Sitio Sublimado de Ropa (Demo)

Sitio web demo para un emprendimiento de sublimación de ropa. Es un proyecto
de práctica (Flask + MySQL + Bootstrap) armado hace unos años, con un
catálogo público de productos y un panel de administración protegido por
login para cargar y borrar productos.

> Estado: demo / proyecto de aprendizaje. No se recomienda usarlo en
> producción tal como está (ver "Mejoras pendientes" al final).

## Stack

- **Python 3.10**
- **Flask** (rutas, sesiones, renderizado de templates Jinja2)
- **Flask-MySQL** (`flaskext.mysql`) para conectar a MySQL/MariaDB
- **python-dotenv** para cargar credenciales desde `.env`
- **MySQL / MariaDB** como base de datos
- **Bootstrap 5** (CSS local en `templates/sitio/css/bootstrap.min.css`)
- **Jinja2** para los templates

## Estructura del proyecto

```
.
├── app.py                       # Aplicación Flask (rutas públicas y de admin)
├── requirements.txt             # Dependencias de Python
├── schema.sql                   # Esquema de la base de datos (tabla productos)
├── .env.example                 # Plantilla de variables de entorno
├── .gitignore
├── README.md
├── entornoUno/                  # Entorno virtual de Python (venv, ignorado en git)
└── templates/
    ├── sitio/                   # Parte pública
    │   ├── cabecera.html
    │   ├── pie.html
    │   ├── index.html           # Home
    │   ├── nosotros.html        # Quiénes somos
    │   ├── productos.html       # Catálogo
    │   ├── css/                 # Bootstrap
    │   └── img/                 # Imágenes de productos (subidas desde el admin)
    └── admin/                   # Panel de administración
        ├── cabecera.html
        ├── pie.html
        ├── index.html           # Dashboard
        ├── login.html           # Formulario de login
        ├── cerrar.html
        └── productos.html       # ABM de productos
```

## Cómo está armado

### Rutas públicas (`/`)

| Ruta          | Función        | Descripción                              |
|---------------|----------------|------------------------------------------|
| `/`           | `inicio`       | Página de inicio.                        |
| `/productos`  | `productos`    | Lista los productos desde la BD.         |
| `/nosotros`   | `nosotros`     | Página estática "Quiénes somos".         |
| `/img/<img>`  | `imagenes`     | Sirve las imágenes de `templates/sitio/img/`. |
| `/css/<css>`  | `css_link`     | Sirve los CSS de `templates/sitio/css/`. |

### Rutas de administración (`/admin/...`)

Todas las rutas de admin validan que exista `session["login"]`; si no,
redirigen a `/admin/login`.

| Ruta                              | Métodos | Descripción |
|-----------------------------------|---------|-------------|
| `/admin/login`                    | GET     | Formulario de login. |
| `/admin/login`                    | POST    | Valida credenciales (`admin` / `12345678`, hardcodeadas) y abre sesión. |
| `/admin/cerrar`                   | GET     | Cierra la sesión. |
| `/admin/`                         | GET     | Dashboard. |
| `/admin/productos`                | GET     | Lista productos. |
| `/admin/productos/guardar`        | POST    | Crea un producto nuevo (sube imagen al servidor). |
| `/admin/productos/borrar`         | POST    | Elimina un producto y su imagen del disco. |

### Base de datos

La aplicación espera una base de datos MySQL/MariaDB llamada `sitio` con
una tabla `productos`. El esquema completo está en `schema.sql`; para
crearla se puede correr:

```bash
mysql -u root -p < schema.sql
```

La tabla que crea es:

```sql
CREATE TABLE productos (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(255) NOT NULL,
    descripcion TEXT,
    imagen      VARCHAR(255),
    url         VARCHAR(255)
);
```

Configuración de conexión (en `app.py`): se lee desde variables de
entorno con `python-dotenv` al iniciar. Hay una plantilla lista en
`.env.example` con todas las claves que la app espera:

```
MYSQL_DATABASE_HOST=localhost
MYSQL_DATABASE_USER=tu_usuario
MYSQL_DATABASE_PASSWORD=tu_password
MYSQL_DATABASE_DB=sitio
FLASK_SECRET_KEY=cambiame-por-algo-aleatorio
ADMIN_USER=admin
ADMIN_PASSWORD=12345678
```

### Subida de imágenes

En `admin_productos_guardar` (app.py:93):

1. Recibe el archivo por `request.files['txtImagen']`.
2. Le antepone al nombre un timestamp `YYYYHHMMSS` para evitar
   colisiones (`horaActual + "_" + _archivo.filename`).
3. Lo guarda en `templates/sitio/img/`.
4. Inserta el producto en la tabla con el nombre de archivo nuevo.

Al borrar (`admin_productos_borrar`, app.py:119), primero busca la
imagen asociada en la BD, la elimina del disco con `os.unlink` y
después borra la fila.

## Cómo levantarlo

1. Clonar el repo y entrar a la carpeta.

2. Crear y activar un entorno virtual:

   ```bash
   python3 -m venv entornoUno
   source entornoUno/bin/activate
   ```

3. Instalar dependencias:

   ```bash
   pip install -r requirements.txt
   ```

   En algunas distros hace falta el paquete `libmysqlclient-dev` /
   `default-libmysqlclient-dev` y `python3-dev` para que
   `flaskext.mysql` compile.

4. Copiar `.env.example` a `.env` y completar los valores:

   ```bash
   cp .env.example .env
   ```

   Editar `.env` con las credenciales reales de MySQL, una
   `FLASK_SECRET_KEY` aleatoria y las credenciales del admin.

5. Crear la base de datos y la tabla `productos` importando el esquema:

   ```bash
   mysql -u root -p < schema.sql
   ```

6. Correr la app:

   ```bash
   python app.py
   ```

   Arranca en `http://localhost:5000` con `debug=True`.

7. Entrar al admin en `http://localhost:5000/admin/login` con las
   credenciales definidas en `ADMIN_USER` y `ADMIN_PASSWORD` del `.env`
   (por defecto `admin` / `12345678`).

## Funcionalidades

- **Home** con un call-to-action al catálogo.
- **Catálogo público** que muestra los productos con imagen, nombre,
  descripción y un botón/link a una URL externa (por ejemplo, link de
  compra en MercadoLibre/WhatsApp).
- **Login de administrador** con credenciales fijas.
- **ABM de productos** desde el panel: alta (con imagen) y baja (borra
  la imagen del servidor).
- **Cierre de sesión** (`/admin/cerrar`).

## Cosas a tener en cuenta / mejoras pendientes

- Las credenciales se leen de `.env`, pero la contraseña del admin se
  sigue comparando en plano (sin hash). Conviene migrar a algo como
  `werkzeug.security` o un sistema de usuarios real.
- `flask.run(debug=True)` no es apto para producción. Para
  producción usar `gunicorn` o `waitress` detrás de un reverse proxy.
- No hay edición de productos, solo alta y baja.
- Las imágenes se guardan con permisos por defecto del usuario que
  corre Flask; no hay validación de tipo/tamaño de archivo.
- El bug original en `app.py:124` (`nuevoNombre` puede llegar unbound
  si no se sube archivo) sigue presente.

## Licencia

Proyecto de práctica personal. Usar como punto de partida, no como
producto final.
