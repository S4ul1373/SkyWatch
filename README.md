El proyecto SkyWatch CDMX aborda el reto de integrar el monitoreo activo y la visualización
de datos en tiempo real. Nuestro objetivo principal fue desarrollar una solución que utilizara
Zabbix Cloud para supervisar la ingesta de datos de tráfico aéreo sobre la Ciudad de México
(CDMX) y, lo más importante, que lograra reflejar las automatizaciones del monitoreo
directamente en una interfaz web reactiva.
La solu ción implementada cumple con todos los requerimientos:
1. Captura datos de vuelos activos de la API de OpenSky y los persiste en una Base de
Datos (DB).
2. Zabbix Cloud monitorea activamente métricas críticas de esta DB y del estado de la
API.
3. Creamos una aplicación web clara y funcional.
4. El mecanismo central es la sincronización en tiempo real mediante Webhooks de
Zabbix y WebSockets en la aplicación web, garantizando que cada alerta o
automatización de Zabbix se traduzca en un indicador visual o un mensaje inmediato
para el usuario.
El resultado es un sistema de observabilidad de extremo a extremo que no solo muestra
datos de vuelos, sino que también notifica activamente sobre el estado de su propia
infraestructura.
Introducción y Alcance del Reto
1. Introducción al Reto
El Hackathon planteó el desafío de fusionar el monitoreo de infraestructura con la
experiencia del usuario final. Decidimos aplicar esta meta al monitoreo del tráfico aéreo
sobre CDMX, un caso de uso que exige alta disponibilidad de datos y respuesta rápida ante
anomalías. El proyecto se basa en el uso de la API pública de OpenSky como fuente de
datos y Zabbix Cloud como el motor de monitoreo y automatización.
2. Objetivo General
Desarrollar una solución integral que combine el monitoreo activo con Zabbix Cloud y una
aplicación web interactiva que muestre datos de vuelos comerciales sobre la Ciudad de
México, y que refleje las automatizaciones del monitoreo directamente en la interfaz web
en tiempo real.
3. Alcance del Proyecto (Requerimientos del Reto)
Para cumplir con el objetivo, se implementaron las siguientes fases de acuerdo con el
escenario propuesto:
• Adquisición de Datos: Consulta de la API de OpenSky con filtros geográficos
específicos para aislar el tráfico sobre CDMX.
• Persistencia: Almacenamiento eficiente de los datos de vuelo en una base de datos,
optimizada para consultas de alta frecuencia.
• Monitoreo con Zabbix Cloud: Configuración de Zabbix para la supervisión de
métricas clave como el conteo de vuelos, el estado de la API y los registros de
inserción. 1
• Visualización Web: Creación de un dashboard que muestre los vuelos activos,
estadísticas, el tráfico aéreo, y el estado general del sistema.
• Sincronización Reactiva: Implementación de un canal de comunicación para que los
Triggers de Zabbix generen indicadores visuales, mensajes o actualizaciones de
contadores en la aplicación web inmediatamente.
 Arquitectura Técnica de la Solución

4. Componentes y Arquitectura
La solución se construyó sobre una arquitectura de tres capas que asegura la observabilidad
de todo el flujo de datos:
Capa 1: Adquisición y Almacenamiento
• Fuente: API pública de OpenSky.
• Motor de Adquisición: Un script de backend (Lenguaje, ej. Python) que funciona
como colector. Este script se encarga de consultar, filtrar y normalizar los datos de
vuelo.
• Base de Datos (DB): [Tecnología de DB con MySQL] utilizada para la persistencia. La
base de datos es el punto neurálgico donde confluyen los datos y desde donde Zabbix
extrae sus métricas.
Capa 2: Monitoreo y Automatización
• Plataforma: Zabbix Cloud. Monitorea el estado de la DB (consultas SQL), el estado
del Motor de Adquisición (simulando el estado de la API) y los recursos del servidor.
• Conexión Clave: Utilización de un Agente Zabbix en el servidor y consultas externas a
la DB para la adquisición de métricas.
Capa 3: Visualización y Feedback Reactivo
• API Gateway: Un backend ligero que actúa como puente. Recibe los Webhooks de
Zabbix y sirve la data de vuelos a la aplicación web.
• Frontend: Aplicación web desarrollada en [Framework, ej. React] que incluye un
mapa interactivo y paneles de control.
• Comunicación Reactiva: Se implementaron WebSockets (ej. Socket.IO) para crear
un canal de comunicación bidireccional y persistente, esencial para que el backend
pueda hacer un broadcast inmediato de las alertas de Zabbix a todos los clientes web
conectados.
Paso 1: Adquisición y Persistencia de Datos
5. Detalle del Proceso de Ingesta
El primer paso práctico fue asegurar un flujo de datos constante y limpio desde la fuente
hasta la persistencia.
5.1. Implementación de la API de OpenSky
Se configuró el script de adquisición para consumir el endpoint de estados de vuelos. La
clave fue aplicar un filtro geográfico (Geofencing) estricto. Se definieron las coordenadas
límite (latitud/longitud) del espacio aéreo de CDMX para reducir la carga de datos y asegurar
que solo se procese información relevante para el reto.
Cada ciclo de consulta incluye manejo de errores de conexión y un parseo de los datos para
seleccionar únicamente los campos necesarios: icao24 (ID único), callsign, latitud, longitud,
velocidad y último contacto.
5.2. Diseño de la Base de Datos
Se optó por MySQL y se diseñó un esquema que prioriza la velocidad de escritura.
El punto de monitoreo crucial es la base de datos. La métrica fundamental de Zabbix
(Conteo de Vuelos) se obtiene mediante una consulta SQL que cuenta los registros
insertados en los últimos 5 minutos, garantizando que solo se consideren vuelos realmente
activos y recientes sobre la zona.
Paso 2: Configuración del Monitoreo con Zabbix Cloud
6. Configuración de Items (Métricas) en Zabbix Cloud
Zabbix Cloud se utilizó para garantizar la observabilidad total de la solución, monitoreando la
salud del proceso y la calidad de los datos.
6.1. Items Críticos
• Conteo de Vuelos Activos: Este es el Item más importante. Se configura mediante
una comprobación de la base de datos (Zabbix Database Monitoring) ejecutando una
consulta SQL que retorna el total de vuelos en el periodo activo.
• Estado del Motor de Adquisición (Simulación API Status): Se configuró un Item
simple para verificar la disponibilidad del script de backend. La caída de este script
simula directamente un fallo de la API externa o un fallo de nuestro colector de datos,
cumpliendo con el requisito de monitorear el Estado de la API.
• Tasa de Inserción de Registros: Un Item secundario que verifica la frecuencia y el
volumen de datos que se escriben en la base de datos, asegurando que el proceso de
ingesta sea continuo y no esté saturado.
• Recursos del Servidor: Monitoreo estándar de CPU, Memoria y Disco del servidor
backend mediante el Agente Zabbix.
Paso 3: Diseño de Automatizaciones (Triggers y Acciones)
7. Implementación de Triggers (Automatizaciones)
Las automatizaciones son el corazón reactivo del sistema. Se definieron Triggers con
distintos niveles de severidad que, al activarse, ejecutan una Acción mediante un Webhook
HTTP hacia nuestro API Gateway.
7.1. Triggers Clave y su Propósito
1. Saturación y Limpieza de BD (Severity: Warning):
o Condición: El Item Conteo de Vuelos Activos supera el umbral de 100 vuelos.
o Propósito: Simula la necesidad de gestionar recursos. El Trigger dispara una
Acción que, al reflejarse en la web, notifica que se ha ejecutado un proceso
de "limpieza activa" o gestión de capacidad.
2. Fallo Crítico de API/Adquisición (Severity: Disaster):
o Condición: El Item Estado del Motor de Adquisición es igual a 0 (caído o no
responde).
o Propósito: Es la alerta más crítica. Su activación dispara un Webhook que la
aplicación web traduce en un Indicador Rojo prominente y un mensaje de
fallo.
3. Tráfico Mínimo (Severity: Average):
o Condición: El Item Conteo de Vuelos Activos cae por debajo de 5 vuelos.
o Propósito: Indica un posible fallo silencioso en la ingesta o un problema de
conectividad con la API. Genera una alerta visible en la web (ej. un Icono de
Alerta).
7.2. Mecanismo de Comunicación entre Zabbix y la aplicación Web.
El flujo de sincronización es el siguiente:
1. Un Trigger se activa en Zabbix.
2. La Acción asociada al Trigger envía un Webhook (petición HTTP POST). Este
Webhook incluye un payload JSON con el ID, la severidad y el nombre del Trigger.
3. Nuestro API Gateway (el backend de la web) recibe la petición.
4. El API Gateway utiliza WebSockets para enviar un mensaje en tiempo real a la interfaz
de usuario.
5. El Frontend escucha el mensaje y actualiza el Estado del Sistema sin necesidad de
recargar la página.
Paso 4: Desarrollo de la Aplicación Web Reactiva
8. Características y UX/UI
La aplicación web fue diseñada para ser la ventana de la observabilidad, mostrando tanto los
datos de vuelo como el estado interno del sistema.
8.1. Componentes del Dashboard
• Mapa de Vuelos Activos: Utiliza una librería de mapas (ej. Leaflet.js o Google Maps
API) para renderizar la posición de cada vuelo activo sobre la geocerca de CDMX,
actualizándose cada [Tiempo, ej. 30 segundos] con los datos de la DB.
• Panel de Estadísticas: Muestra métricas agregadas como el conteo total de vuelos
activos, la velocidad promedio del tráfico aéreo y la altitud máxima detectada.
• Indicador de Estado del Sistema: Es el componente más crucial. Un semáforo o
indicador de estado superior que refleja directamente la severidad de los Triggers
activos en Zabbix Verde Normal Amarillo Warning Rojo Disaster
8.2. Reactividad en la Interfaz (Ejemplos)
La interfaz fue programada para reaccionar a los mensajes de WebSocket provenientes de
Zabbix:
• Mensajes de Alerta: Si el Trigger de Fallo Crítico se activa, aparece una barra roja de
notificación en la parte superior con el texto: "¡Alerta Crítica! API de OpenSky no
responde."
• Actualización de Contador: Si se fuerza el Trigger de Vuelos > 100, el contador de
vuelos baja inmediatamente y aparece el mensaje: "Proceso de limpieza activa en
ejecución."
Resultados Clave y Evidencia de Sincronización
9. Demostración y Prueba de la Automatización
La prueba final del sistema se centra en demostrar que las automatizaciones de Zabbix se
reflejan visiblemente en la aplicación web, cumpliendo el requisito más importante
9.1. Prueba de Escenarios Críticos (Evidencia)
A continuación, se describen los escenarios de prueba realizados y la evidencia que
acompaña a la demostración:
• Escenario 1: Fallo de Adquisición (Disaster)
o Acción de Prueba: Se detiene manualmente el script del Motor de
Adquisición. Zabbix detecta el fallo del Item Estado del Motor de Adquisición.
o Evidencia en Zabbix: Se muestra el Trigger Fallo Crítico de API/Adquisición en
estado PROBLEM.
o Evidencia en la App Web: El Indicador de Estado del Sistema cambia a
ROJO y aparece un mensaje visible con la alerta crítica en menos de [Tiempo,
ej. 5 segundos].
• Escenario 2: Saturación de Vuelos (Warning)
o Acción de Prueba: Se inyectan registros artificiales en la Base de Datos para
forzar que el Item Conteo de Vuelos Activos supere el valor de 100.
o Evidencia en Zabbix: Se activa el Trigger Saturación y Limpieza de BD. La
acción de Webhook se dispara.
o Evidencia en la App Web: El contador de vuelos se actualiza con un valor
inferior (simulando la limpieza) y aparece un mensaje informativo: "limpieza
activa".
9.2. Capturas de la Solución (Demostración Visual)
• [REFERENCIA A LA CAPTURA 1]: Captura de pantalla de Zabbix Cloud mostrando los
tres Triggers principales en estado OK y las gráficas de Conteo de Vuelos Activos en
operación. 
• [REFERENCIA A LA CAPTURA 2]: Captura de pantalla de la Aplicación Web en estado
Normal (Verde), con el mapa mostrando vuelos y las estadísticas activas.
• [REFERENCIA A LA CAPTURA 3]: Captura de pantalla de la Aplicación Web en estado
Crítico (Rojo), mostrando el mensaje de alerta.
Conclusión, Documentación y Evaluación
10. Documentación y Entregables
La solución es totalmente reproducible. El código fuente y las configuraciones de Zabbix
están disponibles en un repositorio.
• Repositorio de Código Completo: https://git-scm.com/book/es/v2/Fundamentosde-Git-Guardando-cambios-en-el-Repositorio
• Aplicación Web Funcional: La aplicación se presenta de manera local desde una de
las laptop de los integrantes
• Zabbix Setup: Las plantillas y configuraciones de Zabbix están incluidas en el
repositorio para facilitar la replicación.
11. Conclusión Final (Pitch)
Hemos creado una solución que fusiona de manera efectiva los mundos de la infraestructura
(Zabbix) y la experiencia de usuario (Web App). El proyecto SkyWatch CDMX demuestra la
capacidad de:
1. Consumir y datos de APIs externas (OpenSky).
2. Implementar un ciclo completo de monitoreo y automatización con Zabbix Cloud.
3. Desarrollar una comunicación entre procesos robusta y reactiva (Webhooks +
WebSockets).
El cumplimiento clave es que cada estado de monitoreo de Zabbix tiene un reflejo tangible,
inmediato y claro en la interfaz web, lo que convierte a nuestra aplicación en un verdadero
panel de observabilidad para el usuario final.
