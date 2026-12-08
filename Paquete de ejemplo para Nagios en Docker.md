# Paquete de ejemplo para Nagios en Docker

Este paquete añade notificaciones por correo usando Postfix incluido en `jasonrivers/nagios`, chequeos de agentes NRPE en Linux y tres ejemplos de plugins: Python para disco, shell para HTTP y shell para unidades systemd. La imagen ya incluye `check_nrpe`; el demonio NRPE se instala en cada equipo Linux remoto, no en el contenedor Nagios. [Imagen Docker](https://hub.docker.com/r/jasonrivers/nagios) [NRPE](https://github.com/NagiosEnterprises/nrpe)

## 1. SMTP para alertas

En el `.env` que usa Compose, configura el host relay y el FQDN. Por ejemplo:

```dotenv
MAIL_RELAY_HOST=smtp.tudominio.com:587
MAIL_INET_PROTOCOLS=ipv4
NAGIOS_FQDN=nagios.tudominio.com
```

La imagen documenta `MAIL_RELAY_HOST`, `MAIL_INET_PROTOCOLS` y `NAGIOS_FQDN`. `MAIL_RELAY_HOST` define el relay de Postfix. La configuración de estas variables no configura por sí sola usuario/contraseña SMTP ni TLS autenticado. Si tu proveedor exige autenticación, usa un relay interno autorizado por IP o configura Postfix mediante una extensión propia del contenedor y un secreto montado como archivo; no guardes la contraseña en Compose ni en Git. [Variables de la imagen](https://hub.docker.com/r/jasonrivers/nagios) [Incidencia de configuración SMTP](https://github.com/JasonRivers/Docker-Nagios/issues/160)

En `nagios/monitoring.cfg`, cambia `CAMBIA_ESTO@tudominio.com` por el destinatario real. El archivo reutiliza los comandos `notify-host-by-email` y `notify-service-by-email` que ya vienen definidos en los objetos por defecto. Nagios solo enviará avisos si las notificaciones están habilitadas y el contacto está asociado al host o servicio. [Notificaciones de Nagios Core](https://assets.nagios.com/downloads/nagioscore/docs/nagioscore/4/en/notifications.html)

## 2. Instalar el agente en cada Linux remoto

Instala el demonio NRPE y los plugins oficiales de Nagios desde los repositorios de tu distribución. Copia `plugins/check_disk_pct.py` y `plugins/check_systemd_service.sh` al directorio `/usr/local/nagios/libexec/` del equipo monitorizado y asigna permiso de ejecución. Python 3 debe estar instalado para el plugin Python.

Añade los comandos de `nrpe/nrpe-custom.cfg` a la configuración del demonio NRPE. Modifica la directiva `allowed_hosts` existente en vez de duplicarla. Sustituye `192.0.2.10` por la IP de origen del contenedor Nagios que ve el equipo remoto. El fichero también asume que los plugins oficiales están en `/usr/lib/nagios/plugins`; algunas distribuciones usan `/usr/lib64/nagios/plugins`.

Reinicia el servicio NRPE. En el firewall del equipo remoto, permite TCP/5666 solo desde la IP origen de Nagios. NRPE ejecuta comandos predefinidos en la máquina remota; por eso este ejemplo no habilita el paso de argumentos arbitrarios del cliente. [Guía NRPE](https://github.com/NagiosEnterprises/nrpe/blob/master/README.md)

## 3. Integrar la configuración Nagios

Conserva la configuración que ya exista en `./etc`; no reemplaces esa carpeta por este fragmento. Copia `nagios/monitoring.cfg` a `./etc/objects/monitoring.cfg` junto a los archivos actuales. Añade esta directiva una sola vez a `./etc/nagios.cfg`:

```cfg
cfg_file=/opt/nagios/etc/objects/monitoring.cfg
```

Copia los scripts en `plugins/` a `./custom-plugins/` del proyecto Compose. El montaje existente los expone en `/opt/Custom-Nagios-Plugins`. Modifica `linux-node` y `192.0.2.20` en `monitoring.cfg` por el nombre e IP reales. Cambia también la URL `https://example.com/` del chequeo HTTP.

El plugin Python de disco se ejecuta en el host remoto a través de NRPE. El plugin shell HTTP se ejecuta dentro del contenedor Nagios y prueba la URL desde la red del contenedor. El plugin shell systemd se ejecuta remotamente a través de NRPE y comprueba `ssh`; ajusta el nombre del servicio si tu máquina usa otro.

## 4. Comprobar y activar

```bash
chmod +x ./custom-plugins/check_disk_pct.py ./custom-plugins/check_http_endpoint.sh ./custom-plugins/check_systemd_service.sh
docker compose config
docker exec nagios /opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
docker compose restart nagios
```

Prueba el agente desde el contenedor, sustituyendo la IP:

```bash
docker exec nagios /opt/nagios/libexec/check_nrpe -H 192.0.2.20 -c check_load
```

El plugin debe emitir una línea de estado y devolver `0` para OK, `1` para WARNING, `2` para CRITICAL o `3` para UNKNOWN. [Guía de plugins Nagios](https://nagios-plugins.org/doc/guidelines.html)

Para verificar el correo, primero prueba el envío desde el contenedor a una dirección válida y revisa los logs de Postfix. Después provoca una alerta de prueba en un servicio. Nagios Core envía el correo mediante el comando de notificación asociado al contacto.

## Fuentes

- [Docker Hub: jasonrivers/nagios](https://hub.docker.com/r/jasonrivers/nagios)
- [Nagios Core: notifications](https://assets.nagios.com/downloads/nagioscore/docs/nagioscore/4/en/notifications.html)
- [Nagios NRPE: README](https://github.com/NagiosEnterprises/nrpe/blob/master/README.md)
- [Nagios Plugins: development guidelines](https://nagios-plugins.org/doc/guidelines.html)
