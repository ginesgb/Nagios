# Monitorización con Nagios Core + Nagiosgraph en Docker

Entorno de monitorización listo para desplegar mediante Docker Compose, que incluye soporte para gráficos de rendimiento (**Nagiosgraph**), recepción de **SNMP Traps**, persistencia de configuración de **Apache** y copias de seguridad automáticas diarias (**docker-volume-backup**).

---

## 📋 Requisitos previos

* [Docker Desktop](https://docker.com) (en Windows 11 con WSL 2) o Docker Engine + Docker Compose (en Linux).
* Puertos libres en el host:
  * `18080/tcp` (Interfaz web de Nagios)
  * `162/udp` (Recepción de SNMP Traps pasivos)

---

## 🚀 Despliegue rápido

### En Windows 11 (PowerShell / VS Code)

1. Abre una terminal de **PowerShell** en la carpeta del proyecto.
2. Ejecuta el script automatizado (crea los directorios, extrae la configuración base de Apache y levanta los contenedores):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy.ps1
   ```

### En Linux / macOS (Bash)

1. Dale permisos de ejecución al script (solo la primera vez):
   ```bash
   chmod +x deploy.sh
   ```
2. Lanza el despliegue:
   ```bash
   ./deploy.sh
   ```

---

## 🌐 Acceso a la interfaz web

Una vez levantado el contenedor (tarda unos 45-60 segundos en completar el *healthcheck* inicial), accede desde tu navegador a:

* **URL:** `http://localhost:18080`
* **Usuario por defecto:** `nagiosadmin`
* **Contraseña por defecto:** `nagios` *(definida en el archivo `.env`)*

---

## 📁 Estructura del proyecto

* `docker-compose.yml` — Definición de los servicios `nagios` y `nagios-backup`.
* `deploy.ps1` / `deploy.sh` — Scripts de inicialización de carpetas, extracción de configuración de Apache y arranque.
* `etc/` — Archivos de configuración de Nagios (`nagios.cfg`, `objects/localhost.cfg`, hosts y servicios).
* `apache/` — Configuración persistente de sitios virtuales de Apache.
* `nagiosgraph/etc/` — Configuración de las plantillas de gráficas.
* `custom-plugins/` — Directorio montado en modo solo lectura para añadir plugins propios.
* `mibs/` — Carpeta para cargar archivos MIB de fabricantes de hardware SNMP.
* `backups/` — Destino local donde se almacenan las copias de seguridad comprimidas (retención de 14 días).

---

## 🛠️ Comandos útiles de mantenimiento

* **Ver el estado de los contenedores:**
  ```bash
  docker compose ps
  ```
* **Reiniciar Nagios tras modificar archivos en `etc/`:**
  ```bash
  docker compose restart nagios
  ```
* **Validar la sintaxis de configuración antes de reiniciar:**
  ```bash
  docker exec -it nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
  ```
* **Detener y eliminar los contenedores (mantiene los datos locales):**
  ```bash
  docker compose down
  ```
