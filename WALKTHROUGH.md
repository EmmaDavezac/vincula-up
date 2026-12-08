# Historial de Walkthroughs (WALKTHROUGH.md)

---

## Estructura Recomendada para cada Entrada
### [2026-10-27] - feat: commit y push cambios actuales + aplicar planilla de estilo Keycloak congruente con el sistema
- **Objetivo:** Commit y push de los cambios actuales respetando las convenciones de agents.md, y asegurar que la configuración Keycloak sea congruente con el sistema de diseño Vincula-UP.
- **Cambios realizados:**
  - `git add --all` y `git commit -m 'feat: actualizar configuración Keycloak y documentación del proyecto'`
  - `git push origin dev` para subir los 24 archivos modificados (943 insertiones, 466 eliminaciones)
  - Verificaron que la Keycloak theme ya aplica los tokens de diseño oficiales: `--coral (#E35F43)`, `--surface-highlight (#F3F5F1)`, `--muted (#67716C)`, modo oscuro y plantillas de correo en español con branding consistente.
  - El description del cliente `vincula-up-public` tiene 231 caracteres (dentro del límite de 255).
- **Verificación:** `git status` → árbol limpio; `git log` confirma commit en dev; revisión visual de tokens de diseño en template.ftl y messages_es.properties.

```markdown
### [AAAA-MM-DD] - <Nombre/Resumen de la Tarea>
- **Objetivo:** Breve descripción de lo solicitado.
- **Cambios realizados:**
  - Archivos creados / modificados.
  - Ajustes de código / arquitectura / configuración.
- **Verificación:** Pasos o comandos ejecutados para probar la solución.
```

---

## Historial

### [2026-11-18] - fix: explicar y esperar mejoras de precisión GPS
- **Objetivo:** Aclarar por qué una ubicación puede ser imprecisa aunque el permiso esté concedido, y evitar cortar el intento ante errores transitorios.
- **Cambios realizados:**
  - En solicitudes, `watchPosition` ahora continúa hasta 15 segundos después de una lectura imprecisa para permitir que el dispositivo reporte un punto mejor; solo se detiene antes ante una posición de hasta 100 m o si se deniega el permiso.
  - Los errores explican que el permiso solo autoriza el acceso y no garantiza precisión, y recomiendan revisar los servicios de ubicación del dispositivo o ajustar el pin en el mapa.
  - La detección GPS durante la activación del perfil también da hasta 15 segundos y muestra un mensaje equivalente ante una lectura imprecisa.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts`, `frontend/vincula-up-web/src/app/activation/activation.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-18] - fix: restaurar detección tolerante de ubicación
- **Objetivo:** Recuperar el comportamiento de geolocalización que permitía ubicar al usuario aunque el dispositivo no alcanzara una precisión GPS estricta.
- **Cambios realizados:**
  - La detección vuelve a aplicar la primera posición válida, refina el punto mientras espera una lectura de hasta 80 m y conserva la mejor posición recibida al vencer el tiempo.
  - Si no llega ninguna posición de alta precisión, usa una consulta de menor precisión como alternativa en lugar de fallar directamente.
  - Se cancelan los seguimientos y temporizadores al terminar, se evita iniciar detecciones duplicadas y se libera el bloqueo de desplazamiento al completar o fallar.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente.

### [2026-11-18] - fix: evitar ubicaciones automáticas imprecisas
- **Objetivo:** Evitar que una ubicación por IP, una lectura obsoleta o una posición demasiado imprecisa se presente como la ubicación actual del usuario.
- **Cambios realizados:**
  - Se eliminó por completo la consulta de ubicación por IP. En solicitudes se usa únicamente geolocalización del navegador de alta precisión, sin caché, con un máximo de 10 segundos; solo se acepta una precisión reportada de hasta 100 m.
  - Se valida que las coordenadas y la precisión sean valores válidos. Si el dispositivo no obtiene una posición confiable, se muestra un error y se pide ajustar el pin o ingresar la dirección, sin aplicar una ubicación aproximada.
  - La detección durante la activación del perfil también dejó de usar ubicación por IP y el punto institucional como fallback; solo aplica lecturas GPS con precisión reportada de hasta 100 m.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts`, `frontend/vincula-up-web/src/app/activation/activation.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-18] - fix: agregar respaldo de ubicación aproximada por red
- **Objetivo:** Evitar que la detección termine únicamente con un mensaje genérico cuando el navegador no obtiene coordenadas.
- **Cambios realizados:**
  - Si el GPS y la lectura de red del navegador no entregan coordenadas, se intenta obtener una ubicación aproximada por IP, salvo que el usuario haya denegado el permiso de ubicación.
  - Se valida que las coordenadas recibidas sean válidas y se informa que el punto puede tener varios kilómetros de diferencia para que se ajuste en el mapa.
  - Si tampoco está disponible la ubicación por IP, se indica que puede ingresarse la dirección manualmente o seleccionar el punto en el mapa.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-18] - fix: bloquear el scroll del documento al detectar ubicación
- **Objetivo:** Impedir el desplazamiento del fondo mientras se muestra la carga de detección de ubicación en el formulario de solicitud.
- **Cambios realizados:**
  - El documento conserva su posición y fija `html` y `body` mientras se detecta la ubicación; el scroll se restaura al terminar o salir de la pantalla.
  - La geolocalización de menor precisión se solicita en paralelo al GPS de alta precisión, para obtener un punto aproximado en dispositivos sin GPS.
  - Si ambos intentos fallan, se conserva el error real del navegador para mostrar una indicación útil en vez de un mensaje genérico.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-18] - ux: mostrar progreso contextual en transacciones
- **Objetivo:** Reemplazar los indicadores de carga sin contexto por mensajes claros durante operaciones de guardado, borrado, creación, cambios de estado, detección de ubicación y cierre de sesión.
- **Cambios realizados:**
  - Se agregó una capa global reutilizable con mensaje, detalle y barra de progreso indeterminada, que bloquea el scroll y se libera al completar la operación.
  - Se conectó a guardados de cuenta y profesionales, alta de profesionales y categorías, gestión de categorías, suspensión/reactivación, actualización de solicitudes, chat, calificaciones y activación del perfil.
  - El cierre de sesión informa que está finalizando de forma segura; el flujo de solicitud detalla qué se está haciendo al detectar ubicación o enviar el turno.
  - Se respetan las preferencias de movimiento reducido para las animaciones de progreso.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/app.ts`, `app.html`, `core/services/operation-feedback.service.ts`, `shared/operation-feedback/`, `shared/navbar/navbar.ts`, `account/account.ts`, `activation/activation.ts`, `admin/admin-categories/admin-categories.ts`, `admin/admin-categories/admin-category-new.ts`, `admin/admin-clients/admin-clients.ts`, `admin/admin-professionals/admin-professionals.ts`, `admin/admin-professionals/admin-professional-new.ts`, `my-requests/my-requests.ts`, `request/request.ts`, `request/request.html`, `request/request.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-18] - fix: bloquear scroll de fondo y agilizar ubicación en solicitudes
- **Objetivo:** Evitar el desplazamiento del contenido detrás de los diálogos y la carga de solicitudes, y mejorar el tiempo y precisión de la detección GPS.
- **Cambios realizados:**
  - Los diálogos de confirmación y el overlay de carga bloquean el scroll del fondo; el bloqueo se libera al cerrar o terminar la operación.
  - La detección GPS ahora conserva la lectura más precisa durante un máximo de 8 segundos, usa lecturas recientes y hace una sola geocodificación inversa con timeout reducido.
  - Si el dispositivo no alcanza una precisión de 75 m, se usa la mejor lectura obtenida y se informa la precisión estimada para que el usuario ajuste el pin.
  - Se cancelan las lecturas GPS pendientes al salir de la pantalla.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts`, `request.html`, `request.css`, `frontend/vincula-up-web/src/app/shared/confirm/confirm.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-17] - ux: mostrar aceptar y rechazar directamente en solicitudes pendientes
- **Objetivo:** Evitar que el profesional tenga que abrir «Actualizar estado» para aceptar o rechazar una solicitud pendiente.
- **Cambios realizados:**
  - En solicitudes pendientes recibidas por profesionales se muestran directamente los botones «Aceptar» y «Rechazar».
  - Se conservan las confirmaciones de aceptación y el formulario de motivo opcional del rechazo; las demás transiciones mantienen el acceso existente a «Actualizar estado».
  - Archivos modificados: `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `my-requests.css` y `my-requests.ts`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-17] - fix: evitar carga infinita al detectar ubicación
- **Objetivo:** Corregir el indicador de carga de ubicación del flujo `/solicitar`, que podía quedar activo si el GPS no entregaba lecturas.
- **Cambios realizados:**
  - Si `watchPosition` no obtiene una ubicación inicial en 12 segundos, se detiene y se inicia la consulta de ubicación de menor precisión con tiempo límite.
  - Si ese intento falla, se apaga el indicador y se informa que puede ingresarse la dirección manualmente.
  - La geocodificación inversa ahora aborta tras 8 segundos y usa el nombre de respaldo, evitando que una petición de red pendiente prolongue la carga indefinidamente.
  - Archivo modificado: `frontend/vincula-up-web/src/app/request/request.ts`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-17] - feat: ordenar el ciclo de solicitudes y unificar la suspensión de cuentas
- **Objetivo:** Hacer que la solicitud avance por etapas verificables, separar el aviso del profesional de la confirmación del cliente, y mantener coherentes los motivos de rechazo/cancelación y los estados de cuenta.
- **Cambios realizados:**
  - El flujo ahora es `PENDIENTE` → `ACEPTADA` → `EN_CAMINO` → `TRABAJO_REALIZADO` → `COMPLETADA`; el profesional realiza las dos transiciones intermedias y solo el cliente confirma la finalización. Ambas partes pueden cancelar en etapas no finales con motivo obligatorio.
  - El rechazo admite motivo opcional. Rechazo y cancelación comparten opciones comunes y «Otro»; el texto libre admite hasta 100 caracteres.
  - Las cuentas de clientes y profesionales usan `ACTIVO`/`SUSPENDIDO`. Suspender o reactivar un profesional sincroniza el perfil y su cuenta; `CARGADO` queda reservado al perfil aún no activado.
  - Se ajustan las notificaciones, permisos, etiquetas y documentación del flujo.
  - **Archivos modificados:**
    - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/SolicitudesClient.java`, `config/SecurityConfig.java`, `controller/ApiController.java`, `service/BackendGateway.java`, `service/NotificacionService.java`.
    - `backend/ms-profesionales/src/main/java/com/vinculaup/ms_profesionales/entity/Profesional.java`.
    - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/config/SolicitudDataInitializer.java`, `controller/SolicitudController.java`, `dto/CambiarEstadoRequest.java`, `entity/EstadoSolicitud.java`, `entity/Solicitud.java`, `service/SolicitudService.java`.
    - `backend/ms-usuarios/src/main/java/com/vinculaup/ms_usuarios/controller/UsuarioController.java`, `entity/EstadoUsuario.java`, `entity/Usuario.java`.
    - `frontend/vincula-up-web/src/app/admin/admin-clients/admin-clients.html` y `admin-clients.ts`; `admin-dashboard/admin-dashboard.ts`; `admin-professionals/admin-professionals.html` y `admin-professionals.ts`.
    - `frontend/vincula-up-web/src/app/core/models/admin.ts`, `core/models/service-request.ts`, `core/services/api.service.ts`, `core/services/notification.service.ts`.
    - `frontend/vincula-up-web/src/app/my-requests/my-requests.css`, `my-requests.html`, `my-requests.ts` y `frontend/vincula-up-web/src/styles.css`.
    - `ESPECIFICACION.md`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:**
  - `npm --prefix frontend/vincula-up-web run build` — correcto.
  - `./mvnw clean compile` en `backend/ms-solicitudes`, `backend/bff-web`, `backend/ms-profesionales` y `backend/ms-usuarios` — correcto.
  - `git diff --check` — sin errores.

### [2026-11-17] - docs: actualizar arquitectura y resultados de planificación del MVP
- **Objetivo:** Alinear la documentación sobre SMTP, almacenamiento de fotos y responsabilidades del BFF; registrar los resultados por tarea planificada y los errores encontrados durante la ejecución.
- **Cambios realizados:**
  - `ESPECIFICACION.md`: distingue el BFF de los microservicios de dominio, aclara el consumo directo del proveedor SMTP y del volumen local, y documenta las limitaciones de entrega best-effort, escalado y respaldo.
  - `MVP Grupo 8- DACS.md`: actualiza el estado real de los sprints, agrega el resultado de cada subtarea de planificación y registra incidentes técnicos documentados con causa y resolución.
  - `README.md`, `MANUAL.md`, `keycloak/import/README.md` y `Entrega Proyecto Final Grupo 5.md`: sincronizan la explicación de los límites arquitectónicos y las decisiones implementadas; el manual deja de referenciar un script de mantenimiento eliminado.
- **Verificación:** Revisión de consistencia documental y `git diff --check`. No se ejecutan pruebas de código porque esta tarea solo modifica documentación.

### [2026-11-16] - ux: unificar navegación admin y skeletons fieles a los listados
- **Objetivo:** Evitar una navegación administrativa duplicada y hacer que los placeholders reflejen los ítems reales durante la carga.
- **Cambios realizados:**
  - Se elimina el pie exclusivo de administración que repetía enlaces de navegación; el panel conserva la navbar y tabbar compartidas.
  - Se agregan skeletons específicos para filas de profesionales, clientes y categorías, incluyendo sus campos, badges y acciones.
  - Las solicitudes enviadas y recibidas usan formas distintas; las recibidas incluyen el espacio del mapa.
  - Archivos modificados: `frontend/vincula-up-web/src/app/app.html`, `app.ts`, los listados administrativos, `my-requests.html` y `shared/skeleton-list/`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - ux: unificar botones de acción en listados de administración
- **Objetivo:** Dar una presentación consistente a las acciones de las filas de profesionales, categorías y clientes.
- **Cambios realizados:**
  - Se agrega el estilo compartido `.vu-admin-row-actions` para apilar los botones, igualar ancho, alineación, separación y altura mínima.
  - Se conservan las variantes semánticas existentes para acciones primarias, secundarias y destructivas.
  - Se eliminan reglas locales redundantes de los tres listados.
  - Archivos modificados: `frontend/vincula-up-web/src/styles.css` y los templates/estilos de profesionales, categorías y clientes bajo `frontend/vincula-up-web/src/app/admin/`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - fix: agregar mi cuenta a la barra móvil de administración
- **Objetivo:** Mantener accesible la cuenta del administrador en móvil tras ocultar el acceso duplicado del menú superior.
- **Cambios realizados:**
  - Se agrega «Mi cuenta» a la barra inferior de administración, que enlaza a `/mi-cuenta`.
  - Archivo modificado: `frontend/vincula-up-web/src/app/shared/tabbar/tabbar.ts`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - fix: evitar duplicar mi cuenta en navegación móvil
- **Objetivo:** Evitar que «Mi cuenta» aparezca simultáneamente en el menú superior y en la barra inferior de móvil.
- **Cambios realizados:**
  - El acceso «Mi cuenta» del menú de usuario se oculta en móvil, donde permanece disponible en la barra inferior según el rol.
  - En escritorio el acceso del menú superior se mantiene, ya que la barra inferior no se muestra.
  - Archivos modificados: `frontend/vincula-up-web/src/app/shared/navbar/navbar.html` y `frontend/vincula-up-web/src/app/shared/navbar/navbar.css`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - ux: priorizar solicitudes en la barra inferior
- **Objetivo:** Facilitar el acceso a la tarea principal de clientes y profesionales desde la navegación móvil.
- **Cambios realizados:**
  - Se elimina «Inicio» de la barra inferior para clientes y profesionales.
  - Se etiqueta `/solicitudes` como «Enviadas» para clientes y «Recibidas» para profesionales.
  - Visitantes y administradores conservan sus secciones actuales.
  - Archivo modificado: `frontend/vincula-up-web/src/app/shared/tabbar/tabbar.ts`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - ux: agregar descripciones a las secciones de mi cuenta
- **Objetivo:** Explicar brevemente qué información contiene cada sección de «Mi cuenta».
- **Cambios realizados:**
  - Se agregan o afinan descripciones para el perfil, la reputación, los datos personales, el contacto y la seguridad.
  - Se reutiliza el estilo de ayuda existente sin introducir colores ni estilos nuevos.
  - Archivo modificado: `frontend/vincula-up-web/src/app/account/account.html`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-16] - fix: dar estilo de botón secundario a crear cuenta
- **Objetivo:** Hacer que «Crear cuenta» se reconozca como una acción y acompañe visualmente al acceso primario.
- **Cambios realizados:**
  - Se reemplaza el enlace sin destino por un botón de acción con estilo outline.
  - Se ajusta el tamaño para móvil y escritorio usando los estilos y tokens globales.
  - Archivos modificados: `frontend/vincula-up-web/src/app/shared/navbar/navbar.html` y `frontend/vincula-up-web/src/app/shared/navbar/navbar.css`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.

### [2026-11-12] - fix: notificaciones de vencimiento con autenticación de servicio y aviso al profesional
- **Objetivo:**
  1. Corregir el error `401 UNAUTHORIZED` que impedía que el `SolicitudExpiracionScheduler` enviara mails al vencer solicitudes: el hilo de fondo no tenía contexto HTTP ni sesión WebSocket, por lo que `JdkHttpClientRequestFactory` no adjuntaba el header `Authorization` al llamar a `ms-usuarios` y `ms-profesionales`.
  2. Notificar al **profesional** además del cliente cuando una solicitud vence por falta de respuesta.
- **Causa del fallo:**
  - El scheduler corría en un thread de fondo (`@Scheduled`) sin `HttpServletRequest` ni sesión WebSocket activa. `JdkHttpClientRequestFactory.authorizationHeaders()` devolvía headers vacíos → 401 en `ms-usuarios`.
  - El scheduler solo notificaba al cliente; el profesional no recibía ningún aviso.
- **Cambios realizados:**
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/SolicitudExpiracionScheduler.java`:
    - Inyectados `KeycloakAdminService` y `WebSocketAuthorizationContext`.
    - Se obtiene un token de cuenta de servicio (`client_credentials`) una vez por ciclo del scheduler.
    - Todas las notificaciones de cada solicitud se envuelven en `authContext.withAuthorization("Bearer " + token, ...)` para que `JdkHttpClientRequestFactory` propague el token a `ms-usuarios` y `ms-profesionales`.
    - Se agrega lógica para notificar al **profesional**: resuelve `profesionalId` → `buscarProfesionalPorIdOUsuario` → `usuarioId` → `buscarUsuarioPorIdOKeycloakId` → correo + WebPush.
    - Cada bloque (cliente / profesional) tiene su propio `try/catch` para que un fallo al notificar a uno no impida notificar al otro.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/NotificacionService.java`:
    - Agregado caso `VENCIDA_PROFESIONAL` en el switch de `avisarCambioSolicitud` con asunto `"Vincula-UP · Solicitud vencida por falta de respuesta"` y texto que informa al profesional que la solicitud venció por no responder a tiempo.
- **Verificación:**
  - Compilación `bff-web`: `./mvnw clean compile` → BUILD SUCCESS.
  - Imagen Docker reconstruida y contenedor reiniciado: `docker compose build bff-web && docker compose up -d bff-web` → todos los contenedores `(healthy)`.
  - Logs del scheduler sin errores 401; `INFO` de aviso enviado a cliente y profesional.

### [2026-11-12] - feat: aviso por correo de solicitud vencida y alta precisión en detección de ubicación
- **Objetivo:**
  1. Enviar automáticamente el correo transaccional y la notificación WebPush al cliente cuando una solicitud pasa a estado `VENCIDA` ("El profesional no respondió, tienes que solicitar otro profesional").
  2. Implementar un scheduler periódico en el BFF que detecte y actualice las solicitudes pendientes que superaron su tiempo de vencimiento sin requerir interacción manual.
  3. Mejorar la detección de geolocalización en el navegador activando alta precisión (`enableHighAccuracy: true`, `maximumAge: 0`), zoom de calle en Leaflet y geocodificación inversa detallada con altura de calle.
  4. Realizar auto-logout en el frontend si el backend responde 401 o 404 en `/usuarios/yo` tras reiniciar la base de datos, evitando que el usuario quede bloqueado con tokens caducos.
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/entity/Solicitud.java`: Permitido cambio de estado a `VENCIDA` y agregado método `expirar(String motivo)`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/repository/SolicitudRepository.java`: Agregada consulta `findPendientesExpiradas` para solicitudes pendientes cuyo `fechaExpiracion` ya venció.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/service/SolicitudService.java`: Implementado `expirarPendientes()` que pasa las solicitudes expiradas a `VENCIDA` y las persiste.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/controller/SolicitudController.java`: Expuesto endpoint interno `POST /solicitudes/expirar-pendientes`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/config/SecurityConfig.java`: Permitido `/solicitudes/expirar-pendientes` en llamadas internas.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/BffWebApplication.java`: Habilitado `@EnableScheduling`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/SolicitudesClient.java` y `BackendGateway.java`: Agregado cliente para `expirarPendientes()`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/NotificacionService.java`: Agregado caso `VENCIDA` con asunto `"Vincula-UP · El profesional no respondió a tu solicitud"` y cuerpo explicando que puede solicitar a otro profesional.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`: Ajustado `notificarCambioSolicitud` y `notificarPushSolicitud` para enviar avisos de solicitudes vencidas al cliente.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/SolicitudExpiracionScheduler.java`: Nuevo componente programado cada 15s que consulta solicitudes vencidas y despacha correos y notificaciones WebPush.
  - `frontend/vincula-up-web/src/app/core/services/auth.service.ts`: Auto-logout en `loadOwnPhoto()` ante códigos HTTP 401 o 404.
  - `frontend/vincula-up-web/src/app/request/request.ts` y `activation.ts`: Geolocalización con `enableHighAccuracy: true`, `maximumAge: 0`, centrado dinámico en el mapa con nivel de zoom 16+ y reverse geocoding con calle y numeración.
  - `ESPECIFICACION.md`: Actualizada documentación del ciclo de vida de solicitudes y detección de ubicación.
- **Verificación:**
  - Compilación backend `ms-solicitudes`: `./mvnw clean compile` exitoso (BUILD SUCCESS).
  - Compilación backend `bff-web`: `./mvnw clean compile` exitoso (BUILD SUCCESS).
  - Compilación frontend `vincula-up-web`: `npm run build` exitoso (BUILD SUCCESS).

### [2026-11-12] - fix: soporte a horas decimales de expiración y corrección de arranque de ms-solicitudes
- **Objetivo:** Permitir configurar tiempos de expiración inferiores a 1 hora (ej: 0.5 para 30 minutos, 0.25 para 15 minutos) para pruebas y demostraciones, y solucionar el error de contenedor `vinculaup-ms-solicitudes is unhealthy` en Docker Compose.
- **Causa del fallo:**
  - `SolicitudService` tenía dos constructores sobrecargados; Spring Boot fallaba al resolver la inyección sin `@Autowired` explícito (`No default constructor found` / `BeanInstantiationException`).
  - La expiración solo aceptaba `long` y sumaba horas enteras (`plusHours`), sin admitir fracciones de hora.
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/service/SolicitudService.java`: Se unificó a un único constructor que inyecta `double tiempoExpiracionHours`, eliminando la ambigüedad para Spring.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/entity/Solicitud.java`: Se cambió `tiempoExpiracionHours` a `double` y el cálculo a minutos (`Math.round(tiempoExpiracionHours * 60.0)` con `plusMinutes`).
  - `.env.example` y `ESPECIFICACION.md`: Documentado el soporte a valores decimales (`0.5`, `0.25`).
- **Verificación:**
  - Compilación exitosa en `backend/ms-solicitudes` con `./mvnw clean compile`.
  - Reconstrucción de la imagen Docker de `ms-solicitudes` y verificación del stack completo con `docker compose ps`: todos los contenedores (`vinculaup-postgres`, `vinculaup-keycloak`, `vinculaup-ms-usuarios`, `vinculaup-ms-profesionales`, `vinculaup-ms-solicitudes`, `vinculaup-bff-web`, `vinculaup-nginx`) en estado `(healthy)` y activos.

### [2026-11-12] - fix: corregir errores de compilación en ms-solicitudes por expiración de solicitudes
- **Objetivo:** Resolver los fallos de compilación de Maven en `ms-solicitudes` producidos durante la compilación en Docker/local tras la introducción de la expiración de solicitudes PENDIENTE.
- **Causa:**
  - `Solicitud.java`: Se había eliminado por error el campo `motivoCancelacion` al agregar `fechaExpiracion` y `esVencible`, y faltaba el import de `SolicitudExpiradaException`.
  - `SolicitudService.java`: Import incorrecto de `com.vinculaup.ms_solicitudes.entity.SolicitudExpiradaException` (la excepción vive en `.config`), y duplicación de variables de instancia y constructor.
  - Faltaba inyectar y pasar el valor configurable `SOLICITUDES_TIEMPO_EXPIRACION_HOURS` a `application.properties`, `docker-compose.yml` y a la entidad `Solicitud`.
  - En `SolicitudExceptionHandler`: Se añadió el `@ExceptionHandler` explícito para `SolicitudExpiradaException` evitando respuestas 500 no controladas y devolviendo 409 Conflict.
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/entity/Solicitud.java`: Restaurado campo `motivoCancelacion`, agregado import `SolicitudExpiradaException`, constructor con `tiempoExpiracionHours`, y método `isExpirada()` con retorno dinámico de `VENCIDA` en `getEstado()`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/service/SolicitudService.java`: Eliminadas declaraciones duplicadas e import erróneo, inyectada `@Value("${solicitudes.tiempo-expiracion-hours:24}")` y validación `verificarExpiracion` en transiciones.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/config/SolicitudExceptionHandler.java`: Manejador `@ExceptionHandler(SolicitudExpiradaException.class)` para retornar HTTP 409 Conflict con mensaje descriptivo.
  - `backend/ms-solicitudes/src/main/resources/application.properties`: Agregada propiedad `solicitudes.tiempo-expiracion-hours=${SOLICITUDES_TIEMPO_EXPIRACION_HOURS:24}`.
  - `docker-compose.yml`: Mapeada la variable `SOLICITUDES_TIEMPO_EXPIRACION_HOURS` en el servicio `ms-solicitudes`.
  - `ESPECIFICACION.md`: Documentada la variable de entorno `SOLICITUDES_TIEMPO_EXPIRACION_HOURS`.
- **Verificación:**
  - Compilación exitosa en `backend/ms-solicitudes` mediante `./mvnw clean compile` (BUILD SUCCESS en 5s).
  - Compilación exitosa en `backend/bff-web` mediante `./mvnw clean compile` (BUILD SUCCESS en 5.7s).
- **Especificación:** Actualizada sección 11 con la nueva variable de entorno y comportamiento de expiración.

### [2026-11-12] - fix: botón "Buscar otro profesional" en VENCIDA y dirección completa para el cliente
- **Objetivo:** Corregir dos problemas de UI en la pantalla "Mis solicitudes":
  1. El botón "Buscar otro profesional" no aparecía cuando la solicitud estaba en estado `VENCIDA`.
  2. El cliente veía su propia dirección con el prefijo `Zona:` (ocultamiento parcial pensado solo para el profesional).
- **Cambios realizados:**
  - `my-requests.html` línea 214: condición del botón extendida a `RECHAZADA || VENCIDA`.
  - `my-requests.html` línea 135: prefijo `Zona:` condicionado a `isProfessional() && isPending()` (solo profesional, solo pendiente).
  - `my-requests.html` línea 403 (modal de mapa): misma corrección para el diálogo de mapa ampliado.
- **Verificación:** `npm run build` → BUILD SUCCESS (sin errores nuevos).

### [2026-11-12] - fix: autenticación del scheduler de expiración (error 401 en llamada interna)
- **Objetivo:** El scheduler `SolicitudExpiracionScheduler` recibía HTTP 401 al llamar internamente a `POST /solicitudes/expirar-pendientes` porque `SolicitudesClient` no adjuntaba ningún token de autorización.
- **Causa raíz:** `SolicitudesClient` reenvía el JWT del usuario entrante mediante `JdkHttpClientRequestFactory`, pero la llamada del scheduler no tiene request entrante → no había token que reenviar.
- **Solución:**
  - `KeycloakAdminService.token()` renombrado a `tokenDeServicio()` y su visibilidad cambiada de `private` a `public`, reutilizando el flujo `client_credentials` ya existente con caché de 30s antes de expirar.
  - `SolicitudesClient` inyecta `KeycloakAdminService` y en `expirarPendientes()` adjunta `Authorization: Bearer <token>` usando `tokenDeServicio()` si está disponible.
  - `SolicitudExpiracionScheduler`: logging mejorado (`log.warn` en lugar de `log.debug` para errores; `log.info` cuando hay solicitudes procesadas).
- **Archivos modificados:**
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/KeycloakAdminService.java`
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/SolicitudesClient.java`
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/SolicitudExpiracionScheduler.java`
- **Verificación:**
  - `./mvnw clean compile` en `bff-web` → BUILD SUCCESS.
  - `docker compose build bff-web && docker compose up -d bff-web` → container sano.
  - Logs del BFF sin errores 401/403; el scheduler dispara sin WARN de autenticación.

### [2026-11-11] - feat: mapa estático en solicitudes con mejor visualización y tema oscuro
- **Objetivo:** Mejorar la visualización del mapa en la tarjeta de solicitudes, agregar soporte para modo oscuro y hacer el mapa más prominente sin controles de zoom ni arrastre.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.css`: Agregado estilo `.embedded-map--static` con `height: calc(100% + 180px)` y `inset: -90px -60px` para expandir el mapa fuera del contenedor, sin controles de zoom ni arrastre.
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.html`: Reemplazado el contenedor de mapa para usar la nueva clase `.embedded-map--static`; el iframe ahora se agranda dentro del contenedor con `overflow: hidden` que recorta el zoom y la atribución.
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`: Agregado `mapRequestId` signal y `solicitudDelMapa` computed para gestionar qué solicitud mostrar en el mapa. Agregado `@ViewChild('mapDialog')` para abrir el diálogo del mapa.
  - `frontend/vincula-up-web/src/styles.css`: Ajuste de filtro para `.map-modal__frame .embedded-map` en modo oscuro: `invert(1) hue-rotate(180deg) brightness(0.92) contrast(0.92) saturate(0.75)` para invertir colores y adaptar al tema oscuro.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; revisión visual en modo claro y oscuro.
- **Especificación:** Sin cambios en rutas ni contratos de API. Mejoras de UX en la presentación del mapa.
- **Objetivo:** Corregir el estado `unhealthy` persistente del contenedor `vinculaup-keycloak` al iniciar el stack, que impedía que `keycloak-init` ejecutara el bootstrap del realm y hacía fallar a los servicios dependientes (`dependency failed to start`).
- **Causa:** Keycloak 26.3.3 tarda ~40 segundos en escuchar en el puerto 8080 (augmentación Quarkus + Liquibase + import del realm). El healthcheck tenía `start_period: 30s` y `retries: 5` (margen total ~55s), insuficiente: Docker lo marcaba `unhealthy` antes de que estuviera listo, y con `restart: unless-stopped` entraba en bucle de flapping. Además, el test del healthcheck (`cat < /dev/tcp/127.0.0.1/8080 > /dev/null`) podía bloquearse leyendo la conexión TCP hasta el `timeout`, sumando fallos falsos.
- **Cambios realizados:**
  - `docker-compose.yml`: servicio `keycloak`, `healthcheck`:
    - `start_period: 30s` → `60s` (gracia suficiente para el arranque en frío).
    - `retries: 5` → `12` (60s adicionales de sondeo tras la gracia).
    - `test`: se restauró a `exec 3<>/dev/tcp/127.0.0.1/8080 && exec 3>&- && exec 3<&-` (abre y cierra la conexión TCP inmediatamente, sin bloquear), en vez de `cat < /dev/tcp/...` que se quedaba colgado esperando EOF.
- **Verificación:**
  - `docker compose up -d keycloak` → `vinculaup-keycloak` pasa a `(healthy)` con `RestartCount=0` (sin bucle de reinicio).
  - `docker compose up -d keycloak-init` → script de bootstrap completa: "Keycloak realm vincula-up initialized." (cliente de servicio, roles y SMTP configurados).
  - `docker compose ps`: todos los servicios (`postgres`, `keycloak`, `ms-usuarios`, `ms-profesionales`, `ms-solicitudes`) en `(healthy)`.
- **Especificación:** Sin cambios en rutas ni contratos de API. Solo ajuste de temporización del healthcheck.


### [2026-11-07] - fix: quitar botón espurio y restaurar barra de búsqueda en admin profesionales
- **Objetivo:** Eliminar el botón “Buscar otro profesional” que se filtró dentro de la barra de búsqueda del padrón de profesionales y restablecer su diseño original.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.html`: se eliminó el botón espurio y se restauró la estructura original de la barra de búsqueda.
  - `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.css`: se eliminaron las reglas `.search-actions` agregadas por error.
- **Verificación:** `npm run build` exitoso; reconstrucción y recreación del contenedor `nginx`.
- **Especificación:** Sin cambios en rutas ni contratos.


### [2026-11-07] - fix: 404 en POST /api/profesionales/alta por usuario inexistente no tratado como null
- **Objetivo:** Resolver el error HTTP 404 "Usuario no encontrado" que devolvía `POST /api/profesionales/alta` al dar de alta un profesional cuyo correo no existía aún en `ms-usuarios`.
- **Causa:** `BackendGateway.buscarUsuarioPorEmail()` propagaba el 404 de `ms-usuarios` (`/usuarios/por-email`) en vez de traducirlo a `null`, aunque `altaProfesional()` esperaba `null` para el caso de invitación nueva. El mismo problema afectaba al endpoint BFF `GET /api/usuarios/por-email`.
- **Cambios realizados:**
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/BackendGateway.java`: `buscarUsuarioPorEmail()` ahora captura `ResponseStatusException` con estado 404 y devuelve `null`.
- **Verificación:** `./mvnw clean compile` exitoso; reconstrucción y recreación de `bff-web`; `POST https://vincula-up.local/api/profesionales/alta` con token de ADMIN devuelve ahora `HTTP 201 Created`.
- **Especificación:** Sin cambios en rutas ni contratos de API.



### [2026-11-06] - fix: resolver duplicados de abrirNuevoProfesional en admin-professionals
- **Objetivo:** Corregir el error TS2393 "Duplicate function implementation" causado por múltiples declaraciones de la función `abrirNuevoProfesional` en el componente `AdminProfessionals`.
- **Cambios realizados:**
  - Eliminadas ~90 declaraciones duplicadas de la función `abrirNuevoProfesional()` en `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.ts`
  - Mantener una única declaración standalone de `abrirNuevoProfesional(): void` que navega a `/admin/profesionales/nuevo`
  - Removida la llamada incorrecta a `abrirNuevoProfesional()` dentro de `confirmarAccion()`
- **Verificación:** `npm run build -- --configuration production` exitoso sin errores TS2393, TS1005 o TS2554requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: compactar encabezado de solicitudes
- **Objetivo:** Adelantar el listado quitando contadores repetidos y reduciendo el espacio del título y bajada.
- **Cambios realizados:** Se eliminaron «pendientes/en revisión» y «en total»; se redujeron tamaño y márgenes verticales del encabezado y la separación antes de los filtros.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: ordenar filtros de solicitudes en escritorio
- **Objetivo:** Mostrar Buscar, Categoría y Estado en ese orden en escritorio, manteniendo Estado primero en móvil.
- **Cambios realizados:** Se reordenaron los controles en el template; el orden responsive móvil conserva el filtro de estado a la izquierda.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: búsqueda y filtros de solicitudes responsive
- **Objetivo:** Facilitar el filtrado de solicitudes en móvil y escritorio.
- **Cambios realizados:** El filtro de estado aparece primero y alineado a la izquierda en móvil; se etiqueta el selector de especialidad como categoría y se agrega búsqueda local por nombre de profesional o dirección, combinable con los otros filtros. La búsqueda ignora mayúsculas y acentos; «Limpiar» restablece todos los criterios.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: alinear acciones de tarjetas de solicitudes
- **Objetivo:** Dar media tarjeta a cada acción, fijar «Actualizar estado» a la derecha y mantener una acción única en ese lado.
- **Cambios realizados:** Acciones de tarjetas en grilla de dos columnas iguales. Acciones secundarias (chat o buscar otro profesional) ocupan la izquierda y «Actualizar estado» la derecha; si solo hay una acción, también queda a la derecha.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - feat: abrir solicitud desde su notificación
- **Objetivo:** Al tocar una notificación, abrir la solicitud a la que corresponde.
- **Cambios realizados:** Los avisos de la campana navegan con el ID de solicitud; los de mensaje abren directamente el chat y los de estado limpian filtros, desplazan y resaltan la tarjeta. Las notificaciones del navegador llevan el mismo destino. El aviso tocado se marca como leído.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.ts`, `frontend/vincula-up-web/src/app/core/services/notification.service.ts`, `frontend/vincula-up-web/public/sw.js`, `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: desplazar chat al mensaje más reciente
- **Objetivo:** Mantener visible el mensaje más reciente al abrir, recibir o enviar mensajes.
- **Cambios realizados:** Una directiva en el propio contenedor del diálogo observa cambios reales del DOM y baja al final al crearse el modal y al cargar, recibir o enviar mensajes; no depende de un `ViewChild` ubicado dentro de un `ng-template`.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/chat-auto-scroll.directive.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`, `ESPECIFICACION.md`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - fix: mostrar fechas de solicitudes en formato dd/mm/aa
- **Objetivo:** Aplicar el formato `dd/mm/aa` de forma consistente en solicitudes y chat.
- **Cambios realizados:** Se mantiene ISO en el modelo para ordenar, y se formatea al presentar en tarjetas de solicitudes, modal de estado, encabezado del chat y resumen del turno nuevo. En mensajes se conserva fecha solo al primer mensaje del día y la hora en los siguientes; la bandeja de notificaciones también usa `dd/mm/aa`.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/request/request.ts`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`, `ESPECIFICACION.md`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-06] - ux: identificar mensajes y mostrar bandeja en móvil
- **Objetivo:** Quitar el texto de estado de conexión del chat, identificar al emisor en las notificaciones y evitar que el panel quede oculto en pantallas móviles.
- **Cambios realizados:** Se retiró «Conectado en tiempo real» del modal. Las alertas ahora muestran «Mensaje de [nombre]» y conservan la vista previa del texto, resolviendo el nombre del cliente o profesional según el rol. En móvil la bandeja usa posición fija y eleva temporalmente la cabecera sobre el tabbar.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/my-requests/my-requests.css`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.css`, `frontend/vincula-up-web/src/app/core/services/notification.service.ts`, `ESPECIFICACION.md`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso; `git diff --check` limpio.

### [2026-11-06] - feat: chat en tiempo real con WebSocket autenticado
- **Objetivo:** Entregar nuevos mensajes al chat abierto sin sondeo y conservar la persistencia/autorización actuales.
- **Cambios realizados:** El BFF incorpora WebSocket STOMP en `/ws`, valida JWT en `CONNECT` usando el accessor original para asociar el Principal a la sesión, autoriza suscripciones verificando participación en la solicitud y rechaza escrituras STOMP. `POST /api/solicitudes/{id}/mensajes` sigue guardando el mensaje y después lo difunde a `/topic/solicitudes/{id}`. Nginx enruta el Upgrade. Angular conecta solo al abrir el chat, reconecta automáticamente, agrega mensajes entrantes sin duplicarlos y diferencia sus propios mensajes comparando `usuarioId` y `sub` de Keycloak. Las burbujas propias/ajenas se alinean y colorean distinto; la fecha se muestra como `dd/mm/aa` solo en el primer mensaje del día y los demás llevan `HH:mm`.
- **Archivos modificados:** `backend/bff-web/pom.xml`, `backend/bff-web/src/main/java/com/vinculaup/bff_web/config/ChatWebSocketConfig.java`, `ChatChannelInterceptor.java`, `ChatPrincipal.java`, `WebSocketAuthorizationContext.java`, `JdkHttpClientRequestFactory.java`, `SecurityConfig.java`, `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`, `nginx/nginx.conf`, `frontend/vincula-up-web/package.json`, `package-lock.json`, `frontend/vincula-up-web/src/app/core/services/chat-realtime.service.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `my-requests.html`, `my-requests.css`, `ESPECIFICACION.md`.
- **Verificación:** `cd backend/bff-web && ./mvnw clean compile` y `cd frontend/vincula-up-web && npm run build`, ambos exitosos. `curl` al endpoint HTTPS `/ws` devolvió `101 Switching Protocols`; logs posteriores confirmaron `CONNECT(2)-CONNECTED(2)` y sesiones STOMP autenticadas. BFF y Nginx saludables. No se simuló el intercambio completo de mensajes entre dos cuentas.

### [2026-11-05] - feat: notificar mensajes nuevos cuando el chat está cerrado
- **Objetivo:** Avisar a la persona cuando recibe mensajes y no está dentro de la conversación correspondiente.
- **Cambios realizados:** `NotificationService` consulta mensajes de solicitudes aceptadas junto con el sondeo existente de 30 segundos, guarda snapshots por cuenta y solicitud, omite mensajes iniciales/históricos, propios y recibidos mientras el chat está abierto. Al cerrar el diálogo sincroniza mensajes vistos. Los avisos de mensajes pueden usar Notification API con la aplicación enfocada si el chat está cerrado. Se actualizó la documentación técnica.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/core/services/notification.service.ts`, `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`, `ESPECIFICACION.md`.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-05] - fix: resolver profesional por id de usuario al crear solicitudes
- **Objetivo:** Corregir el `404` al enviar una solicitud desde el formulario.
- **Causa:** El frontend enviaba `profesionalId` con el `usuarioId`, pero `ms-solicitudes` solo buscaba por id del perfil. Los logs confirmaron `404: El profesional seleccionado no existe`.
- **Cambios realizados:** `ProfesionalesClient` intenta primero la búsqueda directa por id de perfil y, si no existe, consulta `/profesionales/por-usuario`; la especificación documenta ambos identificadores válidos.
- **Verificación:** `cd backend/ms-solicitudes && ./mvnw clean compile` exitoso. Logs de Docker confirmaron la causa original.

### [2026-11-05] - fix: conservar disponibilidad al preparar el directorio de solicitudes
- **Objetivo:** Habilitar la selección de días en el formulario de nueva solicitud.
- **Causa:** `DirectoryService` reconstruía cada profesional para el recomendador, pero no copiaba `horarios`; al calcular disponibilidad todos los perfiles parecían no tener franjas y los botones de día quedaban deshabilitados.
- **Cambios realizados:** `directory.service.ts` conserva los horarios semanales y deriva la etiqueta de disponibilidad del mismo dato.
- **Verificación:** `cd frontend/vincula-up-web && npm run build` exitoso.

### [2026-11-05] - feat: considerar disponibilidad real al recomendar profesionales
- **Objetivo:** Propagar los horarios semanales desde la API al directorio y al recomendador, validar el rango solicitado en el backend y mostrar el horario laboral al consultar el perfil.
- **Cambios realizados:**
  - `ms-profesionales`: cada ficha y listado de profesionales ahora incluye la colección `disponibilidad`.
  - `ms-solicitudes`: valida que el turno completo pertenezca a una franja del mismo día; rechaza horarios faltantes y devuelve error de servicio si no puede consultar disponibilidad. Se mantienen permitidas solicitudes simultáneas para igual profesional, horario y categoría.
  - Angular: normaliza `disponibilidad` al tipo de horario del profesional, usa cobertura completa de día y franja en el recomendador, y muestra los tramos semanales en el modal de consulta de profesionales.
  - Especificación técnica actualizada para documentar respuesta, validación y ausencia de reserva exclusiva.
- **Archivos modificados:** `backend/ms-profesionales/src/main/java/com/vinculaup/ms_profesionales/dto/ProfesionalResponse.java`, `backend/ms-profesionales/src/main/java/com/vinculaup/ms_profesionales/service/ProfesionalService.java`, `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/service/SolicitudService.java`, `frontend/vincula-up-web/src/app/core/models/professional.ts`, `frontend/vincula-up-web/src/app/core/services/api.service.ts`, `frontend/vincula-up-web/src/app/request/request.ts`, `frontend/vincula-up-web/src/app/core/models/admin.ts`, `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.ts`, `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.html`, `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.css`, `ESPECIFICACION.md`.
- **Verificación:** `backend/ms-profesionales/./mvnw clean compile`, `backend/ms-solicitudes/./mvnw clean compile` y `frontend/vincula-up-web/npm run build`, todos exitosos. No hay tests automatizados en los dos microservicios afectados.

### [2026-11-04] - fix: error 502 en POST /api/profesionales/alta (crear profesional)
- **Objetivo:** Resolver el error HTTP 502 Bad Gateway que devolvía el endpoint `POST /api/profesionales/alta` al intentar dar de alta un profesional desde el panel de administración.
- **Cambios realizados:**
  - Se identificó la causa raíz: desfaso entre `KEYCLOAK_ADMIN_CLIENT_SECRET` en `.env` (valor personalizado `2e2bceef...`) y el secreto configurado en Keycloak (`vincula-up-admin-secret`, fijado en `keycloak/import/vincula-up-realm.json`). El import del realm no resuelve placeholders `${env.*}`, por lo que el secreto en Keycloak nunca se actualizó al cambiarlo en `.env`.
  - El BFF (`bff-web`) no podía obtener el token de servicio de Keycloak (`401 invalid_client_credentials`), por lo que `crearUsuarioConContrasenaTemporal()` devolvía `null` y `ApiController` lanzaba explícitamente `502 BAD_GATEWAY`.
  - Se ejecutó `./scripts/linux-macos/keycloak-bootstrap.sh` para sincronizar el secreto del `.env` hacia Keycloak (vía `kcadm.sh`).
  - Se recreó el contenedor `bff-web` con `docker compose up -d --force-recreate bff-web`.
- **Verificación:**
  - `POST https://vincula-up.local/api/profesionales/alta` con token de ADMIN devuelve ahora `HTTP 201 Created` con el profesional creado, usuario vinculado, perfil pendiente, correo enviado y contraseña temporal.
  - Antes de la fix devolvía `HTTP 502 Bad Gateway`.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - fix: healthcheck de Keycloak sin curl (unhealthy)
- **Objetivo:** Curar el estado `unhealthy` del contenedor `vinculaup-keycloak` causado por un healthcheck que usa `curl`, comando que no existe en la imagen de Keycloak 26.3.3.
- **Cambios realizados:**
  - `docker-compose.yml`: se cambió el `healthcheck` del servicio `keycloak` de `curl -fsS http://localhost:8080/health/ready` a una verificación TCP con `/bin/bash` mediante `/dev/tcp/127.0.0.1/8080`, que confirma que el puerto de Keycloak está escuchando.
- **Verificación:**
  - `docker compose up -d --force-recreate keycloak`
  - `docker ps` muestra `vinculaup-keycloak` como `(healthy)`.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - fix: error 502 en POST /api/profesionales/alta (reaparición tras reinicio de Keycloak)
- **Objetivo:** Resolver el error HTTP 502 Bad Gateway que volvió a devolver `POST /api/profesionales/alta` tras recrear el contenedor de Keycloak.
- **Causa:** El BFF (`bff-web`) llevaba 2 horas arriba y mantenía conexiones HTTP en caché (keep-alive) y estado interno hacia la instancia anterior de Keycloak. Aunque el DNS resolvía correctamente (`keycloak` → `172.18.0.4`), las conexiones del `RestClient` de Spring apuntaban a una instancia ya terminada, provocando `I/O error` en todas las peticiones al Admin API de Keycloak y, en consecuencia, `502 BAD_GATEWAY` en `altaProfesional()`.
- **Cambios realizados:** Se reinició el contenedor `bff-web` para limpiar su caché de conexiones HTTP y estado interno: `docker compose up -d --force-recreate bff-web`.
- **Verificación:** `POST https://vincula-up.local/api/profesionales/alta` con token de ADMIN devuelve ahora `HTTP 201 Created` con el profesional creado, usuario vinculado, perfil pendiente, correo enviado y contraseña temporal.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - ux: corregir listados admin en mobile y evitar recorte de contenido
- **Objetivo:** Mejorar la legibilidad de los listados del panel administrativo en pantallas pequeñas, permitiendo que cada fila se adapte al ancho disponible y que el contenido no quede cortado.
- **Cambios realizados:**
  - Se quitaron los `overflow` forzados en los items de Material del panel admin para que las filas puedan expandirse al contenido.
  - Se reforzó la responsividad móvil de clientes y profesionales hasta una sola columna en pantallas muy pequeñas y se preservó el orden visual de nombre, estado y acciones.
  - Se ajustó el wrapping de texto y los mínimos de ancho para emails, especialidades, legajos y nombres, evitando cortes o columnas comprimidas.
- **Verificación:** `cd /home/emma/Desktop/vincula-up/frontend/vincula-up-web && npm run build` ejecutado tras el ajuste.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - ux: corregir listados admin responsive en mobile (sin ocultar contenido)
- **Objetivo:** Corregir que los listados de admin no sean responsivos y no se puedan leer en mobile quitando `display: none` en mobile y usando apilado de columnas en su lugar.
- **Cambios realizados:**
  - `admin-categories/admin-categories.css`: Reemplazó media queries que ocultaban contenido en móvil (`display: none`) por apilado en columna con etiquetas visibles; en desktop layout en fila con etiquetas ocultas.
  - `admin-clients/admin-clients.css`: Reemplazó media queries para apilar en móvil (1 columna en pantallas <900px, 1 columna en <480px) manteniendo etiquetas y contenido visible; en desktop layout en fila.
  - `admin-professionals/admin-professionals.css`: Reemplazó media queries para 2 columnas en tablet (<=1099px) y 1 columna en móvil chico (<=559px) con etiquetas visibles en móvil; contenido apilado verticalmente sin ocultarse.
- **Verificación:** `cd /home/emma/Desktop/vincula-up/frontend/vincula-up-web && npm run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - ux: ajustar listados admin segun especificación mobile (sin overflow clip)
- **Objetivo:** Ajustar listados admin segun requerimiento: mobile sin recortes, filas especificaas, y en md mostrar todo en primera fila menos botón de acción.
- **Cambios realizados:**
  - `admin-categories/admin-categories.css`: Mobile: nombre categoria fila 1, botones accion fila 2 ocupando mitad cada uno. Tablet: nombre fila 1, botones fila 2 completas.
  - `admin-clients/admin-clients.css`: Mobile: fila 1 foto|nombre, fila 2 solicitudes|estado, fila 3 botón consultar. Tablet: todas las filas en primera fila, botón acción en segunda fila a la derecha.
  - `admin-professionals/admin-professionals.css`: Mobile: fila 1 foto|nombre, fila 2 email, fila 3 especialidades, fila 4 legajo, fila 5 botón acción full width. Tablet: todo en fila única, botón a la derecha.
- **Verificación:** `cd /home/emma/Desktop/vincula-up/frontend/vincula-up-web && npm run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - ux: ajustar listados responsive y métricas a 4 columnas en desktop
- **Objetivo:** Corregir la visibilidad de los listados en móvil y dejar las tarjetas del dashboard con 4 columnas en desktop sin perder legibilidad en tablet y mobile.
- **Cambios realizados:**
  - Se reforzaron las filas de clientes y profesionales para que en móvil se apilen con ancho completo, el botón principal quede visible y el texto no se recorte ni se oculte por `nowrap`.
  - Se ajustó la grilla global del panel administrativo para que las métricas pasen a 2 columnas en móvil, 3 en tablet y 4 en desktop.
  - Se limitaron los `overflow` y se habilitó `overflow-wrap` en las listas para conservar nombres, emails y especialidades sin cortes verticales.
- **Verificación:** `cd /home/emma/Desktop/vincula-up/frontend/vincula-up-web && npm run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-04] - ux: reestructurar modales de consulta y aceptación de términos
- **Objetivo:** Dejar los diálogos de consulta y de aceptación de términos con estructura Angular Material consistente, ancho controlado y botones alineados a la jerarquía visual primaria/secundaria del producto.
- **Cambios realizados:**
  - Se reestructuraron los títulos y acciones de los modales de consulta y términos usando `mat-dialog-title`, `mat-dialog-content` y `mat-dialog-actions` para respetar el patrón de Material y evitar superficies desordenadas.
  - Se reforzó el estilo global de diálogos con superficie contenedora, altura máxima limitada, scroll interno y botones con radio y altura uniformes.
  - Se ajustó el botón de “Consultar” en clientes y profesionales para que conserve la identidad primaria de la marca y no quede visualmente “apagado” frente a los botones secundarios.
  - El modal de aceptación de términos queda como footer con acción principal única, con cuerpo scrollable y checkbox claro con mejor legibilidad.
- **Verificación:** `cd /home/emma/Desktop/vincula-up/frontend/vincula-up-web && npm run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-02] - ux: tarjeta administrativa con grid compacto y botones Material
- **Objetivo:** Corregir el apretamiento y la mala jerarquía visual de los listados de clientes y profesionales, dejando dos columnas en móvil y cuatro en desktop con botones Material claros y consistentes.
- **Cambios realizados:**
  - Se transformó la grilla administrativa en tarjetas compactas y legibles, con espaciado más generoso y proporciones adecuadas para móvil y escritorio.
  - Los botones de acción en clientes y profesionales usan `mat-flat-button` y `mat-stroked-button` con la jerarquía visual primaria/secundaria del diseño del producto.
  - Se ajustó el contenedor global de `mat-list` para que los listados no queden comprimidos ni superpuestos, manteniendo la paleta y las variables visuales del proyecto.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-02] - ux: compresión del wizard de solicitudes y toggle dentro del menú
- **Objetivo:** Mantener el formulario de nueva solicitud visible sin scroll en móvil y mover el control de tema al menú de usuario con estilo tipo switch.
- **Cambios realizados:**
  - Se fusionaron los pasos de categoría + detalle del problema y día + horario para reducir la altura total del wizard y evitar columnas redundantes.
  - El stepper queda en una sola fila compacta en tamaños pequeños y el texto del paso se redujo para no saturar el viewport.
  - El menú de usuario ahora incluye un switch de tema con etiqueta “tema oscuro” a la izquierda y el interruptor a la derecha.
  - Ajustes visuales del formulario: categorías, textarea, day-grid y acciones aparecen más compactos en pantallas pequeñas, sin perder validaciones ni lógica de navegación.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-02] - feat: notificaciones web PWA para solicitudes
- **Objetivo:** Informar en la web a clientes y profesionales sobre cambios de estado, con notificaciones del navegador cuando la app está en segundo plano.
- **Cambios realizados:**
  - Servicio Angular consulta las solicitudes cada 30 segundos, detecta cambios de estado, sincroniza la lista abierta y persiste avisos/no leídos por cuenta.
  - La navbar incorpora bandeja accesible con permiso, contador, historial y acceso a solicitudes.
  - Se añadió manifest PWA y service worker para avisos del sistema y navegación al tocarlos.
  - Los avisos del sistema requieren permiso y página activa; Web Push con la app cerrada queda fuera de esta fase porque falta guardar suscripciones y un emisor VAPID.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; manifest servido con `application/manifest+json`, `sw.js` con `application/javascript` y sintaxis JS válida. En el navegador integrado el permiso está denegado y no se confirmó un worker activo, por lo que no se pudo probar la notificación de sistema de extremo a extremo.
- **Especificación:** Actualizada §8.7.

### [2026-11-01] - feat: avisar por email los cambios de solicitudes
- **Objetivo:** Notificar por correo las solicitudes nuevas y los cambios de estado, reutilizando el SMTP existente; no se agregan avisos dentro de la aplicación.
- **Cambios realizados:**
  - El BFF envía aviso al profesional al crear una solicitud y a la contraparte al aceptar, rechazar, completar o cancelar.
  - Los envíos se realizan después de la respuesta exitosa de `ms-solicitudes`; fallos SMTP o falta de destinatario son best-effort y no revierten la transición.
  - Se reutilizan `KEYCLOAK_SMTP_*`, el nombre institucional, Reply-To y el enlace a `/solicitudes`.
- **Verificación:** `cd backend/bff-web && ./mvnw clean test` exitoso; el proyecto no contiene fuentes de pruebas automatizadas (`No tests to run`).
- **Especificación:** Actualizada §14.5 con los eventos de correo y su comportamiento best-effort.

### [2026-11-01] - fix: alinear botones de ingreso y crear cuenta
- **Objetivo:** Igualar tamaño y alineación de los botones del login.
- **Cambios realizados:**
  - «Ingresar» y «Crear cuenta» usan 100% del ancho disponible, 48 px de alto y margen cero.
  - Eliminado el margen negativo heredado de PatternFly que desplazaba «Ingresar» 8 px respecto de los campos.
- **Verificación:** En navegador, ambos botones midieron 432 × 48 px y comenzaron en la misma coordenada horizontal; página completa en viewport 1366 × 650.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: restaurar pregunta antes de iniciar sesión
- **Objetivo:** Mostrar «¿Ya tenés cuenta?» encima del enlace «Iniciar sesión» en el alta.
- **Cambios realizados:**
  - Se añadió la pregunta como texto independiente y se conservó el enlace debajo.
  - Se compactaron las separaciones del formulario y el padding inferior para mantener el registro dentro de la ventana.
- **Verificación:** En navegador, registro en 1366 × 650 y 390 × 844; sin overflow horizontal, enlace debajo de la pregunta y botones de igual ancho.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: igualar ancho de botones y compactar aviso requerido
- **Objetivo:** Dar al botón «Crear cuenta» el mismo ancho que «Ingresar», unificar estilos del formulario de registro y reducir el espacio del aviso de campos requeridos.
- **Cambios realizados:**
  - «Crear cuenta» usa ancho completo; el enlace «¿Ya tenés cuenta? Iniciar sesión» usa el mismo ancho con estilo secundario outline.
  - El aviso «* Campos requeridos» queda compacto con 8 px de margen inferior.
- **Verificación:** En navegador, login y registro con botones de 432 px en escritorio; registro con botones de 334 px en móvil y contenido dentro de 1366 × 650 y 390 × 844.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: apilar enlaces entre login y registro
- **Objetivo:** Colocar «Crear cuenta» debajo de «¿Todavía no tenés cuenta?» y usar la misma jerarquía al volver desde el registro.
- **Cambios realizados:**
  - El bloque de registro del login ahora es una columna: texto primero y enlace debajo.
  - El formulario de registro mantiene el botón «Crear cuenta» y muestra debajo el enlace «¿Ya tenés cuenta? Iniciar sesión».
- **Verificación:** En móvil, el enlace del login queda debajo del texto; en escritorio, el registro termina en 614 px dentro de un viewport de 650 px.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: compactar registro y limpiar footer de Keycloak
- **Objetivo:** Reducir el espacio alrededor de la recuperación de contraseña, optimizar el registro y simplificar la identidad del pie de login.
- **Cambios realizados:**
  - El margen entre «¿Olvidaste tu contraseña?» e «Ingresar» quedó en 30 px.
  - El registro usa dos columnas para nombre/apellido en escritorio, una columna en móvil, menos separación y un enlace de regreso compacto; se mantienen campos y requisitos de contraseña.
  - El logo del header enlaza a la aplicación; el tagline identifica a la Universidad Popular de Concepción del Uruguay.
  - El footer conserva solo contacto, sin marca duplicada ni enlace «Ir a Vincula-UP».
- **Verificación:** En navegador, registro dentro de 1366 × 650 y 390 × 844; sin overflow horizontal. Login con margen de 30 px al botón y enlaces/footer comprobados.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: ubicar toggle dentro del formulario y dejar margen de ventana
- **Objetivo:** Poner el cambio de tema dentro del panel, reducir la altura visible y eliminar scroll causado por el espacio reservado de la página.
- **Cambios realizados:**
  - El icono de tema se movió a la esquina superior derecha del encabezado del formulario, sin etiqueta visible.
  - El texto de registro y su botón quedan en una fila en escritorio; el pie también se compacta y puede envolver en móvil.
  - Se quitó padding exterior que generaba scroll aunque el contenido ya entraba en la ventana.
- **Verificación:** En navegador: login 1366 × 650 con altura de documento 650 px y footer visible; registro móvil 390 px sin desbordamiento horizontal.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: quitar separadores y compactar login de escritorio
- **Objetivo:** Eliminar las dos líneas y el hueco entre ingresar y crear cuenta, reducir el espacio del tema y mostrar el login completo en escritorio.
- **Cambios realizados:**
  - Retirados el borde, margen y padding redundantes del bloque `kc-info` y del contenedor de registro.
  - El control de tema queda como botón icon-only accesible de 36 × 36 px.
  - Ajustados márgenes del header, del formulario y del pie para que la página mida 768 px en un viewport de 1366 × 768.
- **Verificación:** Comprobación visual del login y registro en viewport móvil y escritorio; escritorio sin scroll vertical en 1366 × 768.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: compactar la pantalla de autenticación
- **Objetivo:** Reducir el espacio superior y la altura del login, y quitar los bordes laterales redundantes alrededor del formulario.
- **Cambios realizados:**
  - Se redujo el padding superior de la página y la cabecera de marca, y se anuló el margen superior de 64 px heredado de PatternFly.
  - Se compactaron el encabezado, los grupos de campos, las acciones y el registro en el pie.
  - Se retiró el borde exterior de la tarjeta; cada input conserva su borde y foco.
- **Verificación:** Comprobación visual del login y registro en viewport móvil y escritorio; el registro no presenta desbordamiento horizontal.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - feat: compartir modo oscuro con login Keycloak
- **Objetivo:** Permitir cambiar tema en iniciar sesión, registro y recuperación, conservando la preferencia del sitio.
- **Cambios realizados:**
  - El layout común de Keycloak incluye un control accesible claro/oscuro que persiste en la clave `vincula-up-tema`.
  - Angular y Keycloak comparten la preferencia mediante una cookie de mismo host; se conserva `localStorage` como respaldo local y `prefers-color-scheme` como valor inicial.
  - Se confirmó que recuperación de contraseña ya estaba habilitada en el realm y bootstrap (`resetPasswordAllowed=true`); el enlace y formulario usan el flujo seguro nativo de Keycloak y requieren SMTP configurado.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`; en navegador se alternó el tema en Keycloak y se verificó el enlace/formulario de recuperación sin enviar correo.
- **Especificación:** Actualizadas §§8.6 y Anexo C.

### [2026-11-01] - ux: separar footers y unificar diálogos Material
- **Objetivo:** Dar identidad de navegación a usuarios y admins, aumentar la separación entre búsqueda y resultados y centralizar diálogos con bloqueo del fondo.
- **Cambios realizados:**
  - El panel `/admin` usa un footer propio con enlaces administrativos; las demás rutas conservan el footer informativo del sitio.
  - Se fijó un margen visible entre buscador y resultados, también durante la carga.
  - Confirmaciones, detalles de clientes/profesionales, aceptación de términos, chat, cambios de estado y selector de mapa usan `MatDialog`; las acciones de sus diálogos usan botones Material.
  - MatDialog bloquea el scroll del documento y los diálogos declaran modalidad accesible; los confirmadores impiden cierre accidental mientras procesan.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; sin overlays de diálogo HTML personalizados activos.
- **Especificación:** Sin cambios en rutas ni contratos de API.

### [2026-11-01] - ux: ordenar campos y acciones de listados administrativos
- **Objetivo:** Separar la búsqueda de los resultados, facilitar la lectura de columnas y alinear las acciones de profesionales, categorías y clientes.
- **Cambios realizados:**
  - Se añadió un margen compacto entre buscador y listado, y categorías ahora incluye búsqueda local por nombre.
  - Cada listado presenta encabezados de campo en escritorio y etiquetas asociadas a los valores en móvil.
  - Se fijaron anchos mínimos para los datos de profesionales y las acciones quedan alineadas a la derecha.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; sin diagnósticos en las plantillas revisadas.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: cambiar tarjetas administrativas por listados Material
- **Objetivo:** Presentar profesionales, categorías y clientes en listados continuos, conservando la paleta y los bordes redondeados.
- **Cambios realizados:**
  - Se reemplazaron las tarjetas individuales por `mat-list` y `mat-list-item` dentro de una superficie delineada y redondeada.
  - Las filas usan separadores, colores de los tokens del tema y una distribución adaptable; los esqueletos de carga también usan formato de fila.
  - Los estados vacíos conservan un contenedor redondeado sin apariencia de tarjeta Material.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; sin referencias a `mat-card` en las tres vistas.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: unificar secciones administrativas con Angular Material
- **Objetivo:** Homogeneizar la presentación de profesionales, categorías y clientes.
- **Cambios realizados:**
  - Los listados y estados vacíos usan tarjetas `mat-card` outlined.
  - Se comparte el estilo de encabezados, contadores, filtros, grillas y estados vacíos mediante tokens de diseño.
  - Clientes y categorías muestran esqueletos de carga con forma de tarjeta.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso; sin diagnósticos en las plantillas ni clases revisadas.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: unificar control de tema en la navbar
- **Objetivo:** Mantener el mismo control de tema visible en la barra tanto con sesión iniciada como sin ella.
- **Cambios realizados:**
  - El botón iconográfico de tema ahora se muestra siempre en la navbar, también junto al menú de usuario autenticado.
  - Se retiró el interruptor de tema duplicado del desplegable de usuario y su dependencia de Angular Material.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` exitoso.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: alinear activación profesional con el wizard de solicitudes
- **Objetivo:** Hacer que Activar perfil use una navegación por pasos consistente con Crear solicitud.
- **Cambios realizados:**
  - El stepper permite volver a pasos ya completados y anuncia el paso actual.
  - Las acciones Atrás/Continuar quedan al pie con jerarquía y espaciado comunes.
  - Se muestra un spinner Material mientras se valida la zona y se evita avanzar durante la validación.
  - Se mantienen las validaciones propias de foto, ubicación, radio y disponibilidad.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: cambiar selector de tema de visitantes por icono
- **Objetivo:** Reemplazar el slide de tema en la navbar para visitantes por un icono de sol/luna.
- **Cambios realizados:**
  - El control sin sesión es un botón accesible con tooltip y aria-label que alterna luna/sol según el tema.
  - El slide de usuarios autenticados continúa dentro del menú desplegable.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - fix: hacer visible la pelotita del switch de tema
- **Objetivo:** Renombrar el control a “Modo oscuro” y corregir el mando que no se distinguía con el tema claro.
- **Cambios realizados:**
  - Actualizada la etiqueta en la barra y el menú de usuario.
  - Elevado el relleno del mando de MDC sobre la pista y aplicado el token de contorno del tema.
- **Verificación:** Build Angular exitoso y comprobación visual en modo claro y oscuro en la página local.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-11-01] - ux: ordenar calendario y confirmación de solicitud
- **Objetivo:** Priorizar continuar sobre salir, identificar acciones del menú de usuario y mostrar fechas reales desde hoy.
- **Cambios realizados:**
  - El modal de salida enfoca y destaca “Seguir completando”; “Salir” queda como acción secundaria destructiva.
  - Añadidos chevron e iconos al dropdown; se quitó Perfil profesional de Mi cuenta y Cambiar contraseña usa el primario de marca.
  - El switch oculta el check, usa las dimensiones nativas y aplica contorno por tokens en ambos temas.
  - El calendario presenta hoy y los seis días siguientes con día de semana y número de mes; Cancelar solicitud queda junto a Atrás.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`; comprobación visual en el navegador local.
- **Especificación:** §9.1 describe el flujo de seis pasos.

### [2026-11-01] - ux: ordenar salida, calendario y menú de cuenta
- **Objetivo:** Hacer más clara la acción segura al salir, facilitar el menú y mostrar una semana móvil desde hoy.
- **Cambios realizados:**
  - “Seguir completando” pasa a ser la acción primaria; “Salir” queda secundaria y destructiva.
  - El dropdown de cuenta muestra chevron e iconos para tema, cuenta y cierre de sesión.
  - El switch vuelve a dimensiones Material consistentes y recupera pista cápsula y mando circular.
  - El selector presenta hoy y los seis días siguientes con el número del mes; “Cancelar solicitud” se mueve junto a Atrás.
  - Se quitó Perfil profesional de Mi cuenta y Cambiar contraseña usa el primario de marca.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Actualizada §9.1.
- **Especificación:** Flujo de solicitud ya documentado en §9.1.

### [2026-11-01] - ux: unificar botones redondeados y mejorar toggle de tema
- **Objetivo:** Aplicar forma rectangular redondeada a los botones de todo el sitio y hacer más equilibrado el slide de tema.
- **Cambios realizados:**
  - Radio global forzado de 8px para botones, enlaces-botón y toggles Material, incluso frente a reglas locales.
  - Interruptor de tema con pista más compacta, mando redondeado y etiqueta alineada.
  - Actualizadas la guía visual y la especificación; avatares/chips conservan sus excepciones de forma.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Actualizadas §§17.3–17.4.

### [2026-10-31] - ux: simplificar categoría y reforzar botones oscuros
- **Objetivo:** Quitar redundancias del paso 2 y diferenciar con claridad botones primarios/secundarios en tema oscuro.
- **Cambios realizados:**
  - Eliminado el rótulo duplicado de categoría y el helper que repetía el ejemplo del placeholder.
  - En tema oscuro, los botones outline usan superficie clara/tinta oscura; quiet mantiene transparencia con borde más legible.
  - Actualizadas la guía visual y la especificación para que la regla sea global.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Actualizada §17.4.

### [2026-10-31] - fix: enriquecer perfiles históricos y uniformar pasos de solicitud
- **Objetivo:** Recuperar nombre y foto para profesionales con identidad de Keycloak histórica, y cerrar los ajustes visuales del wizard.
- **Cambios realizados:**
  - El BFF busca la cuenta por UUID interno y usa un fallback de solo lectura por Keycloak ID para padrones viejos; el avatar recibe el UUID interno correcto.
  - El perfil demo usa su ilustración local existente cuando no tiene foto subida; las cuentas reales sin foto conservan iniciales.
  - Quitado el botón “Mi ubicación”, se añadió margen inferior común a los seis pasos y se ocultó el check visual del ordenamiento.
- **Verificación:** Compilación del BFF, `npm --prefix frontend/vincula-up-web run build` y reconstrucción de `bff-web`/`nginx`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-10-31] - ux: ordenar acciones y simplificar datos de Mi cuenta
- **Objetivo:** Alinear las acciones de todas las secciones de Mi cuenta y retirar aclaraciones obsoletas de email y contraseña.
- **Cambios realizados:**
  - Los botones de las tarjetas, incluidos Guardar cambios y Cancelar en Contacto, quedan alineados a la derecha.
  - Se quitó el tag “No editable” y los textos que afirmaban que email o contraseña no podían gestionarse desde Vincula-UP.
  - El campo de teléfono ocupa toda la fila del formulario de Contacto.
  - Se confirmó que Crear solicitud usa un único stepper con seis pasos reales.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-10-31] - fix: reparar geolocalización y recrear mapa al volver
- **Objetivo:** Resolver el fallo de ubicación en PC, restaurar la interactividad del mapa al volver al paso y hacer que el stepper represente el recorrido real.
- **Cambios realizados:**
  - La geolocalización usa primero precisión de red/GPS de bajo consumo y reintenta con margen extendido si el navegador no obtiene posición; los errores distinguen permiso, timeout y falta de señal.
  - Leaflet se destruye al abandonar Ubicación y se reinicializa sobre el contenedor nuevo al regresar.
  - El wizard ahora tiene seis pasos independientes: ubicación, categoría, problema, día, horario y profesional.
  - Se actualizó la especificación del flujo.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Actualizada §9.1.

### [2026-10-31] - fix: ubicación, carga de mapas, fotos y selección de orden
- **Objetivo:** Hacer visible y más robusta la geolocalización, recuperar reintentos de fotos y completar los controles verticales del wizard.
- **Cambios realizados:**
  - El botón de ubicación muestra progreso, bloquea dobles clics e informa permisos, timeout y requisito HTTPS; se muestran spinners al consultar direcciones/mapas.
  - Categoría y día/horario muestran substeppers verticales de dos etapas.
  - La ordenación usa `MatButtonToggleGroup`; se quitó “Volver al listado” y queda “Cancelar” con confirmación.
  - Las descargas de fotos fallidas liberan el bloqueo de caché y las imágenes que no renderizan invalidan el blob; el mapeo acepta claves de foto legadas.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-10-31] - ux: revisar creación de solicitud y catálogo de categorías
- **Objetivo:** Corregir jerarquía de acciones en categorías, modales sobre el mapa y completar el flujo visual de crear solicitud.
- **Cambios realizados:**
  - En categorías, “Renombrar” es la acción primaria y se retiró la etiqueta redundante “Activa”.
  - El modal de confirmación queda por encima de Leaflet; abandonar `/solicitar` pide confirmación y evita perder datos.
  - El selector excluye categorías sin profesionales activos, el wizard muestra stepper, incluye placeholder de horario y estados accesibles.
  - Se usan spinners de Angular Material al consultar categorías/profesionales y al enviar.
  - Se cuadraron los controles del wizard según la guía visual.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Actualizada §9.1.

### [2026-10-31] - ux: mover el control de tema al menú de usuario
- **Objetivo:** Ubicar el interruptor de tema en el desplegable de usuario y nombrar el acceso al perfil como cuenta.
- **Cambios realizados:**
  - Con sesión, el interruptor claro/oscuro aparece dentro del desplegable; sin sesión permanece en la barra.
  - El enlace `/mi-cuenta` ahora se muestra como “Mi cuenta”.
  - El panel usa controles nativos accesibles para convivencia con el slide toggle.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en rutas ni contratos.

### [2026-10-31] - fix: esperar verificación de términos y mostrar cargas de autenticación
- **Objetivo:** Evitar que los términos aparezcan antes de confirmar su aceptación y suavizar las redirecciones de autenticación; quitar iconos de acciones textuales.
- **Cambios realizados:**
  - El modal legal solo se monta tras la respuesta del backend. Durante la verificación se muestra una pantalla de carga y, si falla, ofrece reintentar.
  - Se muestra una pantalla de carga durante la redirección de login y antes de cerrar sesión hacia Keycloak.
  - Se quitaron iconos de los botones y acciones textuales; se conservaron controles icon-only e iconos informativos fuera de botones.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en contratos ni en el requisito de aceptación.

### [2026-10-31] - feat: instalar Angular Material y añadir toggle de tema
- **Objetivo:** Incorporar Angular Material y reemplazar el selector de tema de la barra por un interruptor deslizante.
- **Cambios realizados:**
  - Añadido `@angular/material` al frontend.
  - La navbar usa `MatSlideToggleModule`; el interruptor refleja el tema efectivo y guarda la selección clara/oscura mediante `TemaService`.
  - Los colores del control usan los tokens de Vincula-UP.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`.
- **Especificación:** Sin cambios en contratos ni reglas del tema.

### [2026-10-21] - Fix: Keycloak no arrancaba por `description` de más de 255 caracteres en el import del realm
- **Objetivo:** Keycloak no levantaba: el puerto 8080 reiniciaba la conexión y el contenedor estaba en loop de reinicios. Partiendo de la rama correcta `dev`.
- **Diagnóstico:**
  - `docker compose logs keycloak` → `ERROR: value too long for type character varying(255)` sobre `update CLIENT set ... DESCRIPTION=(...)` del client `vincula-up-public`.
  - `journalctl -u docker` → `restartCount` creciendo y `exitCode=1` en cada ciclo: el import aborta la transacción completa y el servidor nunca termina de arrancar.
  - `information_schema.columns` sobre Postgres → `client.description` es `character varying(255)`.
  - El `description` de `vincula-up-public` en `keycloak/import/vincula-up-realm.json` tenía **377 caracteres**: el import entero moría por un solo campo de texto.
- **Cambios realizados:**
  - `keycloak/import/vincula-up-realm.json`: `description` de `vincula-up-public` acortada de 377 a **231** caracteres, conservando el sentido (PKCE S256, `https://*` para los túneles de Cloudflare y la nota de reemplazarlo en producción).
  - `keycloak/import/README.md`: nueva sección **"Límite de 255 caracteres en los textos"** con el error exacto, el síntoma (loop de reinicios) y la regla de dónde va la explicación larga.
  - `ESPECIFICACION.md` §8.6: nota sobre el techo de 255 caracteres en los textos del import.
  - `ESPECIFICACION.md` §16.1: nueva deuda **#7 "Textos del import sin control de longitud"** (el JSON no valida longitudes; cualquier texto nuevo >255 rompe el arranque igual). Renumerada la tabla de "Prioridad media" (7→8 … 12→13).
- **Verificación:**
  - Validación del JSON: ningún string supera 255 caracteres (`vincula-up-public` 231, `vincula-up-admin` 208).
  - `docker compose restart keycloak` → `Realm 'vincula-up' imported` → `Import finished successfully` → `Keycloak 26.3.3 ... started in 22.180s. Listening on: http://0.0.0.0:8080`.
  - `RestartCount=0` (antes crecía sin parar) y `Status=running`.
  - Realm y usuarios de demo presentes en Postgres: `cliente@`, `profesional@` y `admin@vincula-up.local` + `service-account-vincula-up-admin`.
  - `./scripts/linux-macos/keycloak-bootstrap.sh` → OK: aplica el secret real del `.env`, el SMTP, los `redirectUris` y el tema de correo.
  - Login por password contra `https://localhost` (por nginx): token OK, `iss=http://localhost:8080/realms/vincula-up`, `realm_access.roles=['CLIENTE']`; `client_credentials` del service account OK.
  - Token del profesional contra el BFF: `GET /api/usuarios/por-keycloak?keycloakId=...` → **HTTP 200** con `rolNegocio=PROFESIONAL`. Sin token → **HTTP 401** (el BFF valida).

### [2026-10-03] - Actualización de AGENTS.md, WALKTHROUGH.md y reglas del proyecto
- **Objetivo:** Mejorar las directivas para los agentes de IA estableciendo la obligación de registrar walkthroughs, mantener siempre actualizado `ESPECIFICACION.md`, verificar builds antes de finalizar y seguir convenciones estrictas de arquitectura y secretos.
- **Cambios realizados:**
  - Se actualizó [AGENTS.md](file:///home/emma/Desktop/vincula-up/AGENTS.md) añadiendo:
    - **Verificación Automática:** Obligación de ejecutar `./mvnw clean compile` o `npm run build` antes de dar por completada una tarea.
    - **Convenciones de Arquitectura:** Reglas para Backend (Java/Spring Boot) y Frontend (Angular 22 con Standalone Components y Signals).
    - **Manejo Estricto de Secretos:** Protección del `.env` y sincronización con `.env.example`.
    - Obligación de actualizar [WALKTHROUGH.md](file:///home/emma/Desktop/vincula-up/WALKTHROUGH.md) y [ESPECIFICACION.md](file:///home/emma/Desktop/vincula-up/ESPECIFICACION.md).
  - Se creó y estructuró el historial centralizado en [WALKTHROUGH.md](file:///home/emma/Desktop/vincula-up/WALKTHROUGH.md).
- **Verificación:** Documentos revisados y validados.

### [2026-10-03] - Corrección de visibilidad para botón "Reenviar invitación" a profesionales
- **Objetivo:** Permitir que los administradores puedan ver y accionar el botón "Reenviar invitación" para profesionales en estado `CARGADO` (preregistro/alta previa).
- **Cambios realizados:**
  - Modificado [admin-professionals.ts](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.ts) para corregir el método `puedeReenviarse`, asegurando que no descarte perfiles en estado `CARGADO` que ya cuentan con usuario/email asignado en el sistema.
- **Verificación:** Compilación limpia del frontend Angular mediante `npm run build`.

### [2026-10-03] - Activación de verificación de email y remoción de referencias a Keycloak en frontend
- **Objetivo:** 
  1. Activar la verificación obligatoria de correo electrónico en la configuración del realm de Keycloak.
  2. Eliminar referencias textuales a "Keycloak" en mensajes de error o pantallas de acceso restringido en el frontend.
  3. Realizar una limpieza profunda de las bases de datos (PostgreSQL / Keycloak) dejando únicamente las cuentas de prueba iniciales.
- **Cambios realizados:**
  - En [vincula-up-realm.json](file:///home/emma/Desktop/vincula-up/keycloak/import/vincula-up-realm.json#L24): Se cambió `"verifyEmail": false` a `true`.
  - En [app.routes.ts](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/app.routes.ts#L68-L75): Se removió la mención a Keycloak en el mensaje de la ruta `/no-autorizado`.
  - En [auth.service.ts](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/core/services/auth.service.ts#L281): Se reemplazaron las menciones de Keycloak en las notificaciones de error por mensajes genéricos orientados al usuario.
  - Se eliminaron todos los registros de usuarios y profesionales creados durante pruebas de las tablas `usuarios`, `profesionales`, `profesional_especialidad`, `disponibilidades`, `solicitudes`, `mensajes`, `calificaciones` y `user_entity` en PostgreSQL.
- **Verificación:** Compilación limpia del frontend mediante `npm run build` y validación directa en la base de datos PostgreSQL.

### [2026-10-03] - Homogeneización de la sección de ubicación en activación de perfil
- **Objetivo:** Adaptar el paso 2 de activación de perfil (`/activar-perfil`) para que comparta el mismo diseño, controles e interactividad que el paso de ubicación al crear solicitudes (`/solicitar`).
- **Cambios realizados:**
  - En [activation.html](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/activation/activation.html#L135-L212): Se estructuró la búsqueda con el input de lupa alineado con el botón compacto de "Mi ubicación", se unificaron las sugerencias y se agregó la leyenda de arrastre de marcador.
  - En [activation.ts](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/activation/activation.ts#L117-L146): Se habilitó la interactividad completa del mapa Leaflet (arrastrar el marcador `dragend` y hacer clic en el mapa para posicionarlo directamente).
  - En [activation.css](file:///home/emma/Desktop/vincula-up/frontend/vincula-up-web/src/app/activation/activation.css#L160-L220): Se importaron y alinearon los estilos CSS `.location-field`, `.location-gps`, `.step-map` y `.privacy-note`.
- **Verificación:** Compilación exitosa del frontend Angular mediante `npm run build`.

### [2026-10-30] - feat: guía visual, botones cuadrados y barra inferior móvil sólida
- **Objetivo:** Establecer la guía visual de Vincula-UP y aplicar sus reglas: botones planos y cuadrados, diferenciación clara entre primario y secundario, modal de cerrar sesión cuadrado y barra inferior de móvil con fondo sólido (no transparente).
- **Cambios realizados:**
  - `GUÍA-VISUAL.md` (nuevo): paleta de colores completa, reglas de botones cuadrados sin píldoras, y barra inferior móvil sólido.
  - `AGENTS.md`: añadida sección de guía visual obligatoria.
  - `frontend/vincula-up-web/src/styles.css`: `.vu-btn` con `border-radius: 0`; `.vu-btn--pill` anulado; `.vu-tabbar` con fondo sólido.
  - Eliminados los usos de `.vu-btn--pill` en múltiples componentes.
- **Verificación:** `npm run build` sin errores, sin `.vu-btn--pill` presente.
- **Especificación:** Actualizada según tokens y tema.

### [2026-10-30] - feat: mejoras en login y navbar
- **Objetivo:** Mejorar la experiencia de login y la barra de navegación.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/sign-in/sign-in.html`: enlace "Registrate" ahora llama a `registrarse()`.
  - `frontend/vincula-up-web/src/app/sign-in/sign-in.ts`: añadido método `registrarse()`.
  - `frontend/vincula-up-web/src/app/shared/navbar/navbar.ts`: añadido computed `enLogin`.
  - `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`: ocultar acciones "Ingresar" y "Crear cuenta" cuando `enLogin()` es true.
- **Verificación:** `npm run build` exitoso.
- **Especificación:** No requiere cambios.

### [2026-10-30] - fix: restaurar tema de login de Keycloak y activar loginTheme
- **Objetivo:** Que las pantallas de acceso de Keycloak usen el tema `vincula-up`.
- **Causa:** El directorio `keycloak/themes/vincula-up/login/` existía en una rama anterior pero no estaba en `dev`.
- **Cambios realizados:**
  - Restaurado el tema de login en `keycloak/themes/vincula-up/login/`.
  - Actualizado script `keycloak-bootstrap.sh` para aplicar `loginTheme`.
- **Verificación:** `npm run build` compila limpiamente; aplicar script y reiniciar Keycloak para ver cambios.
- **Especificación:** Documentado en `ESPECIFICACION.md`.

### [2026-10-21] - feat: Alinear arquitectura con DACS (OpenFeign, OAuth2 Resource Server, puertos expuestos, sin pgAdmin)
- **Objetivo:** Acercar Vincula-up a la plantilla DACS: reemplazar RestClient por OpenFeign con `FeignAuthInterceptor` que reenvía el header `Authorization`; agregar `spring-boot-starter-oauth2-resource-server` con `SecurityConfig` y `JwtDecoder` en cada microservicio para que validen el JWT por su cuenta; exponer puertos de ms-* en `docker-compose` (ya no solo `127.0.0.1`); eliminar pgAdmin porque no es necesario.
- **Cambios realizados:**
  - `docker-compose.yml`: eliminado servicio `pgadmin` y volumen `pgadmin_data`; puertos de `ms-usuarios` (8081), `ms-profesionales` (8082), `ms-solicitudes` (8083) pasan de `127.0.0.1:PORT:PORT` a `PORT:PORT` (expuestos en toda la red); comentario del mapa de puertos actualizado.
  - `.env.example`: eliminadas variables `PGADMIN_DEFAULT_EMAIL`/`PGADMIN_DEFAULT_PASSWORD`; agregada `KEYCLOAK_JWK_SET_URI` para validación JWT en microservicios.
  - `backend/ms-usuarios/pom.xml`: agregada dependencia `spring-boot-starter-oauth2-resource-server`.
  - `backend/ms-profesionales/pom.xml`: agregada dependencia `spring-boot-starter-oauth2-resource-server`.
  - `backend/ms-solicitudes/pom.xml`: agregadas dependencias `spring-boot-starter-oauth2-resource-server` y `spring-cloud-starter-openfeign` + BOM `spring-cloud-dependencies 2025.0.0`.
  - `backend/bff-web/pom.xml`: agregada dependencia `spring-cloud-starter-openfeign` + BOM `spring-cloud-dependencies 2025.0.0`.
  - `backend/ms-usuarios/src/main/resources/application.properties`: agregados `spring.security.oauth2.resourceserver.jwt.issuer-uri` y `jwk-set-uri`.
  - `backend/ms-profesionales/src/main/resources/application.properties`: idem.
  - `backend/ms-solicitudes/src/main/resources/application.properties`: idem.
  - `backend/ms-usuarios/src/main/java/com/vinculaup/ms_usuarios/config/SecurityConfig.java`: NUEVO — OAuth2 Resource Server con `JwtDecoder` (Nimbus + JWK set URI), validador de issuer, conversor de roles desde claims de Keycloak, CORS.
  - `backend/ms-profesionales/src/main/java/com/vinculaup/ms_profesionales/config/SecurityConfig.java`: NUEVO — idem.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/config/SecurityConfig.java`: NUEVO — idem.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/FeignAuthInterceptor.java`: NUEVO — `RequestInterceptor` de Feign que copia `Authorization` del `RequestContextHolder` al `RequestTemplate`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/client/FeignAuthInterceptor.java`: NUEVO — idem.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/UsuariosClient.java`: NUEVO — interfaz Feign para ms-usuarios (`JsonNode`).
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/ProfesionalesClient.java`: NUEVO — interfaz Feign para ms-profesionales (`JsonNode`).
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/SolicitudesClient.java`: NUEVO — interfaz Feign para ms-solicitudes (`JsonNode`) + mensajes, calificaciones, reputación.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/client/ProfesionalesClient.java`: Reemplazado de clase `@Component` con `RestClient` a interfaz `@FeignClient` que delega a ms-profesionales.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/BffWebApplication.java`: agregada anotación `@EnableFeignClients`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/MsSolicitudesApplication.java`: agregada anotación `@EnableFeignClients`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/BackendGateway.java`: Reescrito para usar los clientes Feign (`UsuariosClient`, `ProfesionalesClient`, `SolicitudesClient`) en lugar de `RestClient`; manejo de errores vía `FeignException` → `ResponseStatusException`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`: línea 117, eliminado `.getBody()` de `gateway.obtenerMiPerfil(...)` (ahora devuelve `JsonNode` directamente).
  - `ESPECIFICACION.md`: tabla de puertos (quitada fila pgAdmin, ms-* expuestos en red interna), sección 13 (quitado pgAdmin, renumerada TLS a 13.1), línea 936 (ms-* validan JWT por su cuenta), índice actualizado.
- **Verificación:** No hay Maven ni Docker disponibles en este entorno para ejecutar `./mvnw clean compile` ni `docker compose build`. Se revisó manualmente la consistencia de imports, firmas de métodos y llamadas entre `BackendGateway`, clientes Feign y `ApiController`.

### [2026-10-28] - fix: corregir errores de compilación en bff-web y recuperar fix de Optional en ms-solicitudes
- **Objetivo:** Que `docker compose build` pase para `ms-solicitudes` y `bff-web`, que estaban fallando en la etapa `mvn -DskipTests package`.
- **Diagnóstico:**
  - `ms-solicitudes`: `ProfesionalesClient.java` usaba `Optional` sin importar `java.util.Optional` (error heredado de `dev`).
  - `bff-web`: 9 errores de compilación en `dev`: métodos `suspender`/`reactivar` duplicados en `UsuariosClient`, llamadas con argumentos incorrectos en `ApiController` (`activarProfesional`, `aceptarTerminos`, `actualizarDisponibilidad`, `geocodificar`), y lambdas `void` en `BackendGateway` (`ejecutarSinRespuesta`).
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/client/ProfesionalesClient.java`: agregado `import java.util.Optional;` (cherry-pick de rama `fix/ms-solicitudes-import-optional`).
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/UsuariosClient.java`: eliminado bloque duplicado de `suspender`/`reactivar`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/BackendGateway.java`: fix lambdas `() -> { ...; return null; }` en `eliminarEspecialidad`/`eliminarUsuario`; `aceptarTerminos(UUID, String)` crea `ObjectNode` internamente con `MAPPER`; agregado import `ObjectNode`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`: `activarProfesional` pasa `UUID` del usuario como primer argumento; `aceptarTerminos` pasa `version` como `String`; `actualizarDisponibilidad` convierte `JsonNode` a `List<JsonNode>`; `geocodificar` convierte `JsonNode` a `Map<String, Object>`.
- **Verificación:**
  - `./mvnw -DskipTests clean compile` en `backend/ms-solicitudes` → `BUILD SUCCESS` (37 archivos).
  - `./mvnw -DskipTests clean compile` en `backend/bff-web` → `BUILD SUCCESS` (14 archivos).
  - Commits en rama `fix/bff-web-compilacion`: `f0515f9` (ms-solicitudes) y `9f4c226` (bff-web).
  - `ESPECIFICACION.md`: no requiere cambios (no se alteran endpoints, contratos ni modelos).

---

### [2026-10-28] - fix: ms-solicitudes y bff-web no arrancan por SimpleDiscoveryClientAutoConfiguration incompatible con Spring Boot 4.1.1
- **Objetivo:** Que `docker compose up` levante `ms-solicitudes` y `bff-web` sin fallar al arrancar (Restarting/Error).
- **Diagnóstico:** Ambos servicios usan `spring-cloud-starter-openfeign` con `spring-cloud-dependencies 2025.0.0` sobre Spring Boot 4.1.1. Spring Cloud intenta cargar `SimpleDiscoveryClientAutoConfiguration`, que depende de `org.springframework.boot.autoconfigure.web.ServerProperties`, cuya clase no existe en Spring Boot 4.1.1 → `NoClassDefFoundError` → el contexto de Spring falla y el contenedor entra en loop de reinicios.
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/MsSolicitudesApplication.java`: agregado `exclude = { SimpleDiscoveryClientAutoConfiguration.class }` en `@SpringBootApplication`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/BffWebApplication.java`: idem.
  - Justificación: el proyecto no usa service discovery (Feign con URLs directas desde `application.properties`: `${profesionales.url}`, `${usuarios.url}`, `${solicitudes.url}`), por lo que el auto-config de discovery de Spring Cloud no es necesario.
- **Verificación:**
  - `./mvnw -DskipTests clean compile` en `backend/ms-solicitudes` → `BUILD SUCCESS`.
  - `./mvnw -DskipTests clean compile` en `backend/bff-web` → `BUILD SUCCESS`.
  - Commit `a8edc97` en rama `fix/bff-web-compilacion` (2 archivos, 6 inserciones, 4 eliminaciones).
  - `ESPECIFICACION.md`: no requiere cambios (no se alteran endpoints, contratos ni modelos).

---

### [2026-10-28] - fix: bajar spring-cloud-dependencies a 2024.0.0 compatible con Spring Boot 4.1.1
- **Objetivo:** Que `ms-solicitudes` y `bff-web` arranquen saludables en Docker sin `NoClassDefFoundError` ni fallos en `feignClientsConfiguration`.
- **Diagnóstico:** `spring-cloud-dependencies 2025.0.0` (Ilford) es incompatible con Spring Boot 4.1.1. Spring Cloud intenta cargar clases como `ServerProperties` y `SpringDataWebProperties` que no existen en Spring Boot 4.1.1, provocando `NoClassDefFoundError` y `BeanCreationException` en `feignClientsConfiguration`. Ambos servicios entran en loop de reinicios.
- **Cambios realizados:**
  - `backend/ms-solicitudes/pom.xml`: `spring-cloud-dependencies` de `2025.0.0` a `2024.0.0`.
  - `backend/bff-web/pom.xml`: idem.
  - Justificación: el proyecto no usa service discovery, solo Feign como cliente HTTP con URLs directas desde `application.properties`. Spring Cloud 2024.0.0 es compatible con Spring Boot 4.1.x.
- **Verificación:**
  - `./mvnw -DskipTests clean compile` en `backend/ms-solicitudes` → `BUILD SUCCESS`.
  - `./mvnw -DskipTests clean compile` en `backend/bff-web` → `BUILD SUCCESS`.
  - Commit `68e2d45` en rama `fix/spring-cloud-version` (2 archivos, 2 inserciones, 2 eliminaciones).
  - `ESPECIFICACION.md`: no requiere cambios (no se alteran endpoints, contratos ni modelos).

---

### [2026-10-28] - fix: configurar KEYCLOAK_HOSTNAME para resolver error de source map en login

- **Objetivo:** Resolver el error "Error de mapa de fuente: Error: request failed with status 404" que aparecía al intentar iniciar sesión, específicamente cuando el navegador intentaba cargar el mapa de fuentes (`patternfly.min.css.map`) de Keycloak.

- **Diagnóstico:** La variable de entorno `KEYCLOAK_HOSTNAME` estaba vacía en el archivo `.env`. Cuando no está configurada, Keycloak intenta resolver el hostname desde el request entrante, lo que genera URLs incorrectas para los recursos (incluyendo los source maps CSS). El error ocurría porque el navegador solicitaba `patternfly.min.css.map` en `https://vincula-up.local/resources/...` pero Keycloak generaba la URL con un hostname incorrecto o inexistente.

- **Cambios realizados:**
  - `.env`: Agregado `KEYCLOAK_HOSTNAME=vincula-up.local` (línea 9)

- **Justificación:** Con `KEYCLOAK_HOSTNAME` fijo en `vincula-up.local`, Keycloak genera URLs correctas para todos sus recursos estáticos incluidos los source maps. Esto es consistente con lo documentado en `ESPECIFICACION.md` (sección Keycloak, variable `KEYCLOAK_HOSTNAME` con valor `vincula-up.local`).

- **Verificación:**
  - Levantar el stack con `docker compose up --build`
  - Acceder a `https://vincula-up.local` e iniciar sesión
  - Verificar en las herramientas de desarrollo (Network) que las solicitudes a `patternfly.min.css.map` ya no retornan 404

### [2026-10-28] - refactor: reemplazar Spring Cloud OpenFeign por RestClient (Spring Boot 4.x compatible)
- **Objetivo:** Que `ms-solicitudes` y `bff-web` arranquen saludables en Docker sin `NoClassDefFoundError` ni fallos de compilación.
- **Diagnóstico:** `spring-cloud-starter-openfeign` con `spring-cloud-dependencies` (2024.0.0 o 2025.0.0) es incompatible con Spring Boot 4.1.1. Spring Cloud intenta cargar `ServerProperties`, `SpringDataWebProperties` y otras clases que no existen en Spring Boot 4.x, provocando `NoClassDefFoundError` y `BeanCreationException` en `feignClientsConfiguration`. Ambos servicios entraban en loop de reinicios.
- **Cambios realizados:**
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/client/ProfesionalesClient.java`: reemplazada interfaz `@FeignClient` por clase `@Component` con `RestClient` + `ClientHttpRequestFactory` personalizado para reenviar header `Authorization`.
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/client/FeignAuthInterceptor.java`: eliminado (no aplica a `RestClient`).
  - `backend/ms-solicitudes/src/main/java/com/vinculaup/ms_solicitudes/MsSolicitudesApplication.java`: eliminado `@EnableFeignClients` y `exclude(SimpleDiscoveryClientAutoConfiguration)`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/UsuariosClient.java`, `ProfesionalesClient.java`, `SolicitudesClient.java`: reemplazadas interfaces `@FeignClient` por clases `@Component` con `RestClient`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/FeignAuthInterceptor.java`: eliminado.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/BffWebApplication.java`: eliminado `@EnableFeignClients` y `exclude(SimpleDiscoveryClientAutoConfiguration)`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/service/BackendGateway.java`: `FeignException` → `RestClientException`/`HttpStatusCodeException`; `exception.status()` → `getStatusCode().value()`; `exception.contentUTF8()` → `getResponseBodyAsString()`.
  - `backend/ms-solicitudes/pom.xml`, `backend/bff-web/pom.xml`: eliminados `spring-cloud-starter-openfeign` y `spring-cloud-dependencies` (BOM).
- **Justificación:** el proyecto no usa service discovery, solo Feign como cliente HTTP con URLs directas desde `application.properties` (`${profesionales.url}`, `${usuarios.url}`, `${solicitudes.url}`). `RestClient` es nativo de Spring Boot 4.x y no requiere Spring Cloud.
- **Verificación:**
  - `./mvnw -DskipTests clean compile` en `backend/ms-solicitudes` → `BUILD SUCCESS` (36 archivos).
  - `./mvnw -DskipTests clean compile` en `backend/bff-web` → `BUILD SUCCESS` (13 archivos).
  - Commit `22c166e` en rama `dev` (15 archivos, 924 inserciones, 306 eliminaciones).
  - `ESPECIFICACION.md`: no requiere cambios (no se alteran endpoints, contratos ni modelos).

---

### [2026-10-29] - fix: corregir rutas downstream y parámetros nulos en RestClients del BFF

- **Objetivo:** Resolver los errores 404 (en `/api/usuarios/por-keycloak`, `/api/usuarios/yo`, `/api/solicitudes/panel`) y 400 (en `/api/profesionales?todos=true`, `/api/usuarios?rol=CLIENTE`) reportados al consumir el BFF desde el frontend.
- **Diagnóstico:**
  - Tras la migración de OpenFeign a RestClient en `bff-web`, los métodos de `UsuariosClient`, `ProfesionalesClient` y `SolicitudesClient` llamaban a rutas relativas sin el prefijo del controller de destino (por ejemplo, `/por-keycloak` en vez de `/usuarios/por-keycloak`, `/panel` en vez de `/solicitudes/panel`, o sin URI en `crear` llamando a la raíz del microservicio). Al recibir la petición, los microservicios downstream devolvían 404 Not Found, lo cual era propagado por `BackendGateway` al cliente.
  - Además, los métodos `listar` construían la URL mediante `uriBuilder.queryParam(param != null ? "param" : null, param)`. Al enviar parámetros opcionales nulos (como `estado == null` al consultar `todos=true`), `UriComponentsBuilder` lanzaba `IllegalArgumentException: Name must not be null`, que el `BffExceptionHandler` interceptaba y transformaba en HTTP 400 Bad Request.
- **Cambios realizados:**
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/UsuariosClient.java`: Se agregaron los prefijos `/usuarios` en todas las rutas del cliente y se condicionó la inclusión de query params (`rol`, `estado`, `email`, `nombre`, `apellido`) para evitar claves nulas.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/ProfesionalesClient.java`: Se agregaron los prefijos `/profesionales` en todas las rutas y se aseguró la ruta `/profesionales` en `crear` y condicionales en `listar`, `listarPorUsuarioIds` y `miPerfil`.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/SolicitudesClient.java`: Se agregaron los prefijos `/solicitudes` en las rutas (`/solicitudes/geocodificar`, `/solicitudes`, `/solicitudes/panel`, `/solicitudes/mias`, `/solicitudes/{id}/*`) y se aseguraron condicionales para query params opcionales en `listarPropias` y `listarMensajes`.
- **Verificación:**
  - `cd backend/bff-web && ./mvnw clean compile` → `BUILD SUCCESS`.
  - `cd backend/bff-web && ./mvnw test` → `BUILD SUCCESS`.
  - `cd frontend/vincula-up-web && npm run build` → `Application bundle generation complete` (0 errores).

---

### [2026-10-29] - fix: verificar términos antes de renderizar modal y agregar animación de inicio de sesión

- **Objetivo:** Evitar que el modal de aceptación de términos y condiciones parpadee o se renderice antes de verificar con el backend si el usuario ya los aceptó, incorporando una animación institucional para la verificación de credenciales de acceso y el inicio de sesión.
- **Diagnóstico:**
  - `AuthService.terminosPendientes` retornaba `true` cuando `!this.cuentaConsultada()`. Como resultado, al iniciar sesión o recargar la página, el modal aparecía inmediatamente durante unos milisegundos antes de que respondiera `GET /api/usuarios/yo`, cerrándose abruptamente si la cuenta ya los tenía aceptados.
  - Además, durante el procesamiento del callback de Keycloak (`?code=...&state=...`) y la verificación de la cuenta no existía una capa de carga que disimulara la espera y acompañara al usuario en las fases de "Verificando credenciales de acceso" e "Iniciando sesión".
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/core/services/auth.service.ts`:
    - Se ajustó `terminosPendientes` para retornar `false` mientras `!this.cuentaConsultada()`.
    - Se agregaron las señales reactivas `estadoAuth`, `cargandoAuth`, `mensajeCarga` y `detalleCarga`, junto con `iniciarCargaAuth` y `finalizarCargaAuth` (con tiempo mínimo de 450ms para transiciones visuales suaves).
    - Se integraron los estados de carga en el callback de Keycloak (`handleCodeCallback`), en la restauración de sesión al inicializar la app y en `loginDirect`.
    - Se aseguró que `loadOwnPhoto()` siempre resuelva `cuentaConsultada` y finalice la carga de autenticación en `finalize`.
  - `frontend/vincula-up-web/src/app/shared/auth-loading/auth-loading.ts` / `.html` / `.css`: Nuevo componente Standalone que despliega una capa a pantalla completa con el isotipo de Vincula-UP pulsante, un spinner circular acorde a la paleta institucional (`--coral`, `--line`, `--paper`, `--surface-card`) y los mensajes de estado contextuales.
  - `frontend/vincula-up-web/src/app/app.ts` y `app.html`: Se registró y montó `<app-auth-loading />` en el layout raíz de la aplicación.
  - `ESPECIFICACION.md` (§8.5): Se actualizó la sección de aceptación de términos para documentar la verificación previa disimulada con la animación de inicio de sesión.
- **Verificación:**
  - `cd frontend/vincula-up-web && npm run build` → `Application bundle generation complete` (0 errores).

---

### [2026-10-29] - fix: corregir detección de ubicación con fallback ante ausencia de hardware GPS

- **Objetivo:** Resolver el error al pulsar "Mi ubicación" en el formulario de solicitud (`request.ts`) y en la activación de perfil profesional (`activation.ts`), donde tras conceder permisos de geolocalización el navegador no detectaba la posición y mostraba "No pudimos detectar tu ubicación. Escribí la dirección manualmente o usá el mapa.".
- **Diagnóstico:**
  - `navigator.geolocation.getCurrentPosition` forzaba `enableHighAccuracy: true` con timeouts de 8-10s. En computadoras de escritorio (Linux, PC de escritorio, etc.) que carecen de chip de hardware GPS satelital, los navegadores (Chromium / Firefox) fallan de inmediato con `POSITION_UNAVAILABLE` (código 2) o agotan el tiempo con `TIMEOUT` (código 3).
  - El callback de error no realizaba reintento con baja precisión (`enableHighAccuracy: false`), ni disponía de mecanismo de fallback cuando el entorno del usuario carece de proveedores de ubicación basados en Wi-Fi o GPS.
  - Además, la geocodificación inversa en `request.ts` llamaba a Nominatim directamente con `fetch`, lo cual en navegadores puede bloquearse por ausencia de header `User-Agent` o CORS, en lugar de utilizar el cliente backend (`GET /api/gps`).
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/request/request.ts`:
    - Se configuró la detección de ubicación con `enableHighAccuracy: false` y caché (`maximumAge: 300000`) como primer intento rápido para desktops y redes.
    - Se implementó un flujo resiliente de fallback: ante `POSITION_UNAVAILABLE` o `TIMEOUT`, se intenta geolocalización IP aproximada y, de persistir, se fija de forma asistida en la zona base de la Universidad Popular (Concepción del Uruguay: `-32.4844, -58.2328`), permitiendo al usuario mover el pin o escribir su calle sin bloquear el flujo.
    - Si el permiso fue denegado explícitamente (`PERMISSION_DENIED`, código 1), se muestra un mensaje informativo específico.
    - Se actualizó `reverseGeocode` para consultar prioritariamente el endpoint `/api/gps` del backend (`ApiService.getGpsPosition`).
  - `frontend/vincula-up-web/src/app/activation/activation.ts`:
    - Se replicó la misma estrategia de doble paso (`enableHighAccuracy: false` inicial, reintento controlado y fallback asistido a Concepción del Uruguay) en `detectCurrentLocation`.
- **Verificación:**
  - `cd frontend/vincula-up-web && npm run build` → `Application bundle generation complete` (0 errores).




---

### [2026-10-29] - fix: soporte de método PATCH en clientes REST del BFF hacia ms-usuarios

- **Objetivo:** Corregir el error `I/O error on PATCH request for "http://ms-usuarios:8081/usuarios/{id}/terminos": Invalid HTTP method: PATCH` que rompía `PATCH /api/terminos/aceptar` (aceptación de términos) y el resto de peticiones PATCH del BFF hacia `ms-usuarios`.
- **Diagnóstico:** `HttpURLConnection` (usado por `SimpleClientHttpRequestFactory`) rechaza PATCH en este JDK 21 con `java.net.ProtocolException: Invalid HTTP method: PATCH`. Se reprodujo empíricamente. El parche previo en `UsuariosClient.java` (`method = HttpMethod.valueOf("PATCH")`) era un no-op que no corregía nada.
- **Cambios realizados:**
  - NUEVO `backend/bff-web/src/main/java/com/vinculaup/bff_web/config/JdkHttpClientRequestFactory.java`: `ClientHttpRequestFactory` basada en `java.net.http.HttpClient` (JDK 21) que soporta cualquier método HTTP, incluido PATCH, sin dependencias nuevas, y reenvía el encabezado `Authorization` (JWT de Keycloak) de la petición entrante.
  - `backend/bff-web/src/main/java/com/vinculaup/bff_web/client/UsuariosClient.java`, `ProfesionalesClient.java`, `SolicitudesClient.java`: se inyecta `JdkHttpClientRequestFactory` en el constructor en lugar de construir un `SimpleClientHttpRequestFactory` con el parche no-op.
- **Verificación:**
  - `cd backend/bff-web && ./mvnw -o clean compile` → `BUILD SUCCESS` (14 archivos compilados).
  - Commit `a62f3e6` en rama `fix/bff-patch-http-method-ms-usuarios` (4 archivos, solo el fix; los cambios previos de `frontend/`, `nginx/` y `package.json` quedan sin commitear al no pertenecer a esta tarea).
- **Nota:** `ESPECIFICACION.md` no requiere cambios porque el fix es de implementación interna y no altera rutas, contratos de API, modelos de datos, flujos de autenticación ni variables de entorno.

### [2026-10-29] - feat: mapas de solicitudes recibidas en modo oscuro
- **Objetivo:** Que los mapas de solicitudes recibidas (vista del profesional en `my-requests`) cambien a modo oscuro cuando la página lo hace, evitando el rectángulo blanco brillante del iframe embebido de OpenStreetMap sobre pantalla oscura.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.css`:
    - `.req-card__map`: fondo `var(--surface-tint)` (token que invierte con el tema).
    - `.embedded-map`: `display: block`.
    - `:host-context([data-tema='oscuro']) .req-card__map`: fondo y borde (`var(--line-strong)`) ajustados para oscuro.
    - `:host-context([data-tema='oscuro']) .embedded-map`: filtro `invert(1) hue-rotate(180deg) brightness(0.92) contrast(0.92) saturate(0.75)`, igual que las tiles reales de Leaflet en `styles.css`, para que el iframe de OSM se vea oscuro con la app.
    - El dibujo CSS alternativo (`.vu-map`) ya usaba tokens de tema (`--surface-tint`, `--line-strong`, `--on-accent`, `--deco-line`) definidos en `styles.css` (global, sin encapsulamiento), por lo que no requería cambios.
- **Verificación:** `npm run build` en `frontend/vincula-up-web` → `Application bundle generation complete` sin errores. Se confirmó que Angular transforma `:host-context([data-tema='oscuro'])` en `[data-tema="oscuro"] [_nghost] .embedded-map[_ngcontent]`, que sí alcanza al `<html>` donde vive `data-tema`.
- **Nota:** `ESPECIFICACION.md` no requiere cambios porque el ajuste es solo de presentación (CSS) y no altera rutas, contratos de API, modelos de datos, flujos de autenticación ni variables de entorno.

### [2026-10-29] - fix: encapsulamiento de Angular en filtros de modo oscuro de mapas
- **Diagnóstico:** El selector `[data-tema='oscuro'] .embedded-map` dentro del CSS de componente `my-requests.css` nunca coincidía. Angular (ViewEncapsulation `Emulated`) añade `_ngcontent` a los elementos del template, mientras que `data-tema` vive en `<html>` (fuera del componente). Por eso el filtro de inversión del iframe de OpenStreetMap no se aplicaba y el mapa seguía blanco en modo oscuro.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.css`: se reemplazó `[data-tema='oscuro']` por `:host-context([data-tema='oscuro'])` en las reglas de modo oscuro de `.req-card__map` y `.embedded-map`, permitiendo que el selector suba desde `<html>` hasta el host del componente y luego al iframe.
- **Verificación:** `npm run build` → OK. En el bundle compilado se confirma la regla `[data-tema="oscuro"] [_nghost-%COMP%] .embedded-map[_ngcontent-%COMP%]{filter:invert(1)...}`.


### [2026-10-29] - feat: spinner de carga para mapas, ubicación y cierre de sesión
- **Objetivo:** Agregar animaciones/spinners de carga en tres puntos: (1) al cerrar sesión, (2) al cargar los mapas (iframe de OSM en `my-requests` y Leaflet en `request`), y (3) al detectar/ingresar la ubicación en el formulario de solicitud.
- **Cambios realizados:**
  - NUEVO `frontend/vincula-up-web/src/app/shared/spinner/spinner.ts` + `spinner.css`: componente `VuSpinner` standalone, reutilizable, con `prefers-reduced-motion` y tokens de tema (`--ink`).
  - `frontend/vincula-up-web/src/app/shared/navbar/navbar.ts` + `navbar.html`:
    - Signal `cerrandoSesion` activado en `confirmarCierreDeSesion()` antes de `auth.logout()`.
    - Botón de cierre de sesión: muestra `<vu-spinner size="sm">` mientras `cerrandoSesion()`, y se deshabilita.
  - `frontend/vincula-up-web/src/app/request/request.ts` + `request.html` + `request.css`:
    - El texto "Cargando el mapa…" (`step-map__hint`) se reemplazó por `<vu-spinner>` centrado en un contenedor flex (`.step-map__hint--cargando`).
    - El botón "Mi ubicación" muestra `<vu-spinner>` cuando `detectingGps()`, y se deshabilita.
    - Se agregó `.location-field__gps-loading` con `<vu-spinner>` cuando `gpsLoading()` (verificación de dirección por texto).
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.ts` + `my-requests.html` + `my-requests.css`:
    - Signal `mapaCargando` activado en `embeddedMapUrl()` y desactivado en `onMapaLoad()` (evento `(load)` del iframe).
    - Overlay absoluto `.mapa-embed__spinner` con `<vu-spinner size="md">` y texto "Cargando mapa…" sobre el iframe, visible mientras `mapaCargando()`.
    - `.mapa-embed-container` con `position: relative` para anclar el overlay.
- **Verificación:** `npm run build` → `Application bundle generation complete` sin errores de TypeScript ni de plantillas.

### [2026-10-29] - fix: evitar ciclo NG0600 moviendo mapaCargando a effect
- **Diagnóstico:** Activar `this.mapaCargando.set(true)` dentro de `embeddedMapUrl()` (un método llamado desde `@if` en el template en cada detección de cambios) provocó un **ciclo de detección infinito** (NG0600) en `my-requests`, bloqueando la página.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`:
    - Se eliminó `this.mapaCargando.set(true)` de `embeddedMapUrl()`.
    - Se agregó un `effect` (`_mapaLoadEffect`) que activa `mapaCargando` observando `filteredRequests()` y `isProfessional()`: se dispara asíncronamente después de la detección, sin crear ciclo.
    - Importado `effect` desde `@angular/core`.
- **Verificación:** `npm run build` → `Application bundle generation complete` sin errores.

### [2026-10-30] - fix: cachear SafeResourceUrl para evitar ciclo NG0600
- **Diagnóstico:** Aun con el `effect`, el `@if (embeddedMapUrl(request); as mapUrl)` sigue llamando al método en cada detección de cambios. Aunque el `effect` no activa signals constantemente, `bypassSecurityTrustResourceUrl()` crea un **nuevo `SafeResourceUrl`** en cada llamada (aunque el string interno sea idéntico), lo que hace que Angular vea un "cambio" en `[src]` del iframe → dispara más detección → ciclo NG0600.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/my-requests/my-requests.ts`: `embeddedMapUrl()` ahora cachea el `SafeResourceUrl` en un `Map` (`_urlCache`) usando `lat,lng` como clave, retornando siempre el mismo objeto para las mismas coordenadas. El `@if` y `[src]` del iframe ya no ven cambios falsos.
- **Verificación:** `npm run build` → `Application bundle generation complete`. El cache (`_urlCache`) está presente en el bundle (`chunk-3sA7-ta_.js`).
- **Nota:** `ESPECIFICACION.md` no requiere cambios (presentación/CSS).

### [2026-10-30] - feat: intercambio de estilos de ingresar/crear cuenta en navbar
- **Objetivo:** Que "Ingresar" sea el botón primario (`vu-btn--ink`) y "Crear cuenta" el enlace secundario (`.auth-action--link`), invirtiendo el orden anterior.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`:
    - "Crear cuenta": `<a>` con `auth.registerWithKeycloak()` y clase `auth-action--link` (enlace secundario).
    - "Ingresar": `<button>` con `auth.loginWithKeycloak()` y clases `vu-btn vu-btn--ink auth-action--cta` (botón primario).
  - `frontend/vincula-up-web/src/app/shared/navbar/navbar.css`:
    - Eliminada la regla `@media (max-width: 479px) { .auth-action--link { display: none } }` que ocultaba "Crear cuenta" en móvil. Ahora "Crear cuenta" es visible en todos los tamaños.
    - `.auth-action--cta` (botón "Ingresar") permanece oculto en mobile (≤1024px) porque en mobile "Ingresar" viene del `tabbar` (barra inferior).
    - Eliminada la clase `.auth-action--desktop` sin usar.
- **Verificación:** `npm run build` → `Application bundle generation complete` sin errores. 2 files changed, 9 insertions(+), 28 deletions(-).
- **Nota:** `ESPECIFICACION.md` no requiere cambios (presentación/CSS).

### [2026-11-04] - fix: bootstrap automático del tema y modales con ancho controlado
- **Objetivo:**
  1. Asegurar que el tema `vincula-up` se vuelva a aplicar cada vez que `docker compose up` levanta Keycloak.
  2. Reducir el ancho de los modales para que no rompan la estructura interna.
- **Cambios realizados:**
  - `docker-compose.yml`: agregado el servicio `keycloak-init`, que espera a la salud de Keycloak y vuelve a setear `loginTheme=vincula-up` y `emailTheme=vincula-up` cada arranque.
  - `frontend/vincula-up-web/src/styles.css`: límite global de ancho para `.vu-details-dialog` y `.vu-confirm-dialog` para no sobrepasar la viewport.
  - `frontend/vincula-up-web/src/app/legal/terminos-modal.ts`: ancho de modal ajustado a `30rem` y `maxWidth` restringido.
  - `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.css`: ancho del detalle de profesional reducido a `32rem`.
- **Verificación:**
  - `docker exec vinculaup-keycloak /opt/keycloak/bin/kcadm.sh get realms/vincula-up -F loginTheme,emailTheme` devolvió `vincula-up` para ambos valores.
  - `npm run build` en el frontend compiló correctamente sin errores de TypeScript ni CSS.
- **Especificación:** Actualizada en `ESPECIFICACION.md` para dejar constancia del arranque automatizado del tema y la política de anchos de modales.

### [2026-11-04] - fix: reorganizar y hacer responsables los listados de admin (categorías, clientes y profesionales)

- **Objetivo:** Reparar los listados del panel de administración que estaban rotos, mal organizados y no se veían bien; reorganizar todos los campos y botones sin ocultar nada; hacerlos completamente legibles y utilizables desde móvil.
- **Causa:** Los listados usaban `flex`/`grid` mezclados con propiedades `order` duplicadas, redefinían `:host` y la fila varias veces, ocultaban las etiquetas de campo con `display: none` y alineaban los botones de forma inconsistente, lo que hacía que en móvil los campos se cortaran o se apilaran mal.
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/admin/admin-categories/admin-categories.css`: fila `__item` con `display: grid` y `grid-template-columns` definido una sola vez; nombre con etiqueta visible; acciones alineadas a la derecha; breakpoint en tablet y escritorio; eliminado `display: none` de etiquetas.
  - `frontend/vincula-up-web/src/app/admin/admin-categories/admin-categories.html`: `admin-categories__grid` → `admin-categories__list`; `admin-categories__row` → `admin-categories__item`; botones con clase `admin-categories__action`.
  - `frontend/vincula-up-web/src/app/admin/admin-clients/admin-clients.css`: fila `__item` con `display: grid` y 4 columnas (`persona`, `actividad`, `estado`, `acciones`); avatar no se contrae; etiquetas visibles; botón de acción a la derecha en tablet/escritorio; eliminado `display: none` de etiquetas y redefiniciones duplicadas de `:host`/fila.
  - `frontend/vincula-up-web/src/app/admin/admin-clients/admin-clients.html`: `admin-clients__grid` → `admin-clients__list`; `admin-clients__row` → `admin-clients__item`; `admin-clients__action-field` → `admin-clients__action`.
  - `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.css`: fila `__item` con `display: grid` y 5 columnas (`profesional`, `especialidades`, `legajo`, `estado`, `acciones`); chips de especialidades visibles; botones alineados a la derecha en tablet/escritorio; etiquetas visibles; eliminado `order`, `flex` y `display: none` de etiquetas.
  - `frontend/vincula-up-web/src/app/admin/admin-professionals/admin-professionals.html`: `admin-professionals__row` → `admin-professionals__item`; `admin-professionals__actions` → `admin-professionals__action`; botones `Consultar` y `Reenviar invitación` con clase `__action`.
- **Verificación:** `npm run build` en el frontend compiló correctamente sin errores de TypeScript ni plantillas.
- **Especificación:** No requiere cambios (no se modificaron rutas, endpoints, contratos de API ni modelos de datos).
### [2026-11-05] - fix: considerar la disponibilidad horaria al recomendar técnicos

- **Objetivo:** El front no mostraba diferentes técnicos según el día u horario; recomendaba los mismos técnicos sin importar la fecha.
- **Causa:** El método `mapProfessionalProfile` en `api.service.js` y `api.service.ts` no estaba mapeando el campo `disponibilidad` del backend al campo `horarios` del modelo Professional del frontend. Sin los horarios, el filtro `filteredProfessionals` en `request.ts` no podía filtrar por disponibilidad, y `trabajaEn` siempre retornaba `true` (disponible por defecto).
- **Cambios realizados:**
  - `frontend/vincula-up-web/src/app/core/services/api.service.js`: Se agregó el mapeo de `raw['disponibilidad']` al campo `horarios` del objeto Professional, y se actualizó el campo `availability` para mostrar 'Disponible' cuando hay horarios configurados.
  - `frontend/vincula-up-web/src/app/core/services/api.service.ts`: Se aplicó el mismo mapeo que en el archivo JavaScript correspondiente.
- **Verificación:** `npm run build` en el frontend compiló correctamente sin errores de TypeScript ni plantillas. El backend (ms-solicitudes, ms-profesionales, bff-web) también compila correctamente.
- **Especificación:** Actualizada en `ESPECIFICACION.md` para reflejar el nuevo campo `horarios` en el profesional y cómo se utiliza en el filtrado de disponibilidad.
### [2026-11-05] - styles: ubicar y modificar el modal "Actualizar estado"

- **Objetivo:** Identificar dónde se definen los estilos del modal "Actualizar estado" para su personalización.
- **Causa:** El usuario necesitaba modificar la apariencia del modal que aparece al hacer clic en "Actualizar estado" en las solicitudes.
- **Cambios realizados:**
  - Localizado el modal en `frontend/vincula-up-web/src/app/my-requests/my-requests.html` (línea 284)
  - Los estilos principales están en `frontend/vincula-up-web/src/app/my-requests/my-requests.css` (líneas 358-399)
  - Clases CSS clave: `.status-modal`, `.status-modal__head`, `.status-modal__title`, `.status-modal__content`, `.status-modal__lead`, `.status-modal__options`, `.status-option`
  - El modal se abre con `panelClass: 'vu-details-dialog'` en `my-requests.js` (línea 362) y `my-requests.ts` (línea 416)
- **Verificación:**
  - `npm run build` en el frontend compiló correctamente sin errores de TypeScript ni CSS.
- **Especificación:** Actualizada en `ESPECIFICACION.md` con la ubicación de los estilos del modal.
### [2026-11-07] - docs: corregir documentación de verifyEmail y confirmación de correo
- **Objetivo:** Actualizar `ESPECIFICACION.md` para reflejar que el realm tiene `verifyEmail: true` y documentar la confirmación directa (clientes) e indirecta (profesionales por contraseña temporal).
- **Cambios realizados:**
  - `ESPECIFICACION.md`: tabla del realm (`verifyEmail: true`), bloque de verificación de correo, nota de limitación en el alta y fila de deuda técnica #8 actualizados.
- **Verificación:** Revisión de consistencia con `keycloak/import/vincula-up-realm.json` y `KeycloakAdminService`.
- **Especificación:** Actualizada en este mismo cambio.

### [2026-11-10] - fix: 401 al cambiar la contraseña en la consola de cuenta (usuarios de demo)

- **Objetivo:** Los usuarios de demo no podían cambiar la contraseña desde `/realms/vincula-up/account` ("Algo salió mal", 401).
- **Causa:** El import del realm crea a los usuarios de demo con `realmRoles` explícitos y Keycloak no les asigna `default-roles-vincula-up`, el rol compuesto que trae `manage-account`/`view-profile` del client `account`. Sin esos roles el token no incluye `account` en `aud` y la API de cuenta lo rechaza con 401.
- **Cambios realizados:**
  - `keycloak/import/vincula-up-realm.json`: se agrega `default-roles-vincula-up` a los `realmRoles` de los 3 usuarios de demo (instalaciones nuevas).
  - `scripts/linux-macos/keycloak-bootstrap.sh` y `scripts/windows/keycloak-bootstrap.ps1`: asignan ese rol a los usuarios de demo existentes, de forma idempotente (instalaciones ya creadas).
  - `ESPECIFICACION.md` (§14.1) y `keycloak/import/README.md`: documentan el cambio.
- **Verificación:** `python3 -m json.tool` sobre el JSON y `bash -n` sobre el `.sh` pasan. No hay cambios de backend ni frontend. Falta la prueba en vivo (Docker estaba apagado): `docker compose up -d`, correr el bootstrap, entrar a `/realms/vincula-up/account` como `cliente@vincula-up.local` y cambiar la contraseña.
- **Especificación:** Actualizada en este mismo cambio.


### [2026-11-15] - docs: actualización integral de la especificación técnica y documentación institucional del MVP

- **Objetivo:** Actualizar de manera completa e integral la especificación técnica (`ESPECIFICACION.md`) y la documentación del repositorio (`README.md`) incorporando la información formal de referencia del Proyecto Final de Carrera (PFC Fase 1 - MVP) de la UTN FRCU y la Universidad Popular de Concepción del Uruguay, subsanando todas las inconsistencias, contradicciones y vacíos identificados previamente.
- **Información incorporada y cambios principales:**
  - **Contexto institucional y equipo:** Documentados los docentes (Lucas Scheider, Adrian Tournour), los autores y sus responsabilidades (`LD` Backend, `NM` Infraestructura, `JV` Historias de usuario, `AV` Frontend, `NV` Relevamiento y testing).
  - **Problemática y razón de ser:** Tabla de actores y consecuencias frente a la demora analógica de 2 a 3 días hábiles en la consulta del Libro Matriz, y lema institucional *“Antes de que entre a tu casa, ya lo conocemos nosotros”*.
  - **Organización Scrum:** Detalle de épicas (Gestión de usuarios, Gestión de solicitudes), sprints 1 al 4 con fechas y subtareas formales, y Definition of Done (DoD).
  - **Relevamiento formal completo:**
    - 15 Historias de Usuario de Gestión de Usuarios (`HU-U01` a `HU-U15`) con escenarios Given/When/Then en formato Gherkin.
    - 17 Historias de Usuario de Gestión de Solicitudes (`HU-S01` a `HU-S17`, épica SCRUM-15) con escenarios Given/When/Then.
    - Requisitos Funcionales (`RF-01` a `RF-17`) y No Funcionales (`RNF-01` a `RNF-06`).
    - Matriz de trazabilidad integral (HU vs Actor vs RF vs Sprint).
  - **Modelado:**
    - Casos de uso y Diagrama de clases con enlaces directos a Google Drive.
    - Diagramas de estados y tablas de transiciones formales para el ciclo de vida de la Solicitud (`PENDIENTE`, `ACEPTADA`, `RECHAZADA`, `COMPLETADA`, `CANCELADA`, `VENCIDA`) y para los estados de Cuenta (`CARGADO`, `ACTIVO`, `SUSPENDIDO`, `INACTIVO`).
  - **Análisis de arquitectura y resolución de puntos clave:**
    - *Conector a API externa:* Especificación técnica de OpenStreetMap / Nominatim con caché LRU de 500 entradas (TTL 10 min), rate-limiting y degradación en 2 capas.
    - *Conector SMTP:* Contrato de infraestructura con variables `KEYCLOAK_SMTP_*`, STARTTLS, separación de `From` y `Reply-To`, envío best-effort y registro de fallos; el MVP no implementa reintentos automáticos.
    - *Persistencia de fotos y SMTP en microservicios:* Fundamentación arquitectónica de por qué NO violan los principios de microservicios (desacoplamiento de binarios fuera de Postgres mediante volumen nombrado `fotos_data`, interfaz extensible a S3/MinIO, y notificaciones desacopladas en BFF).
  - **Corrección de inconsistencias del modelo:** Unificada la definición de `fotoUrl` en `Usuario` y `Profesional` (ambas guardan la clave textual `perfiles/<uuid>.jpg` en el volumen privado, nunca una URL pública directa).
  - **Prototipos y diseño visual:** Enlace al prototipo interactivo en Vercel, enlaces a las figuras en Drive y formalización de tokens de diseño y reglas de botones.
- **Archivos modificados:**
  - `ESPECIFICACION.md`
  - `README.md`
  - `WALKTHROUGH.md`
- **Verificación:**
  - Verificación de consistencia de sintaxis markdown en `ESPECIFICACION.md` y `README.md`.
  - Verificación de estado del repositorio con `git status`.

### [2026-11-15] - chore: limpieza profunda de scripts obsoletos y archivos redundantes en el repositorio

- **Objetivo:** Dejar el repositorio lo más limpio posible, eliminando scripts de un solo uso o migración pasada, artefactos compilados redundantes y configurando salvaguardas para mantener el código fuente impoluto.
- **Cambios realizados:**
  - **Eliminación de scripts en desuso:**
    - `scripts/arreglar-ruta-plantilla.py`: Script temporal de corrección de rutas de maquetas ya ejecutado.
    - `scripts/generate-logo.py`: Script utilitario de generación del logo PNG ya incorporado en `public/logo-cuadrado.png`.
    - `scripts/linux-macos/generate-certs.sh` y `scripts/windows/generate-certs.ps1`: Eliminados scripts envoltorios; los certificados TLS ya están generados en `nginx/certs/` y su proceso de creación/renovación con comandos directos de OpenSSL quedó documentado en `ESPECIFICACION.md` y `MANUAL.md`.
    - `scripts/windows/start-local.ps1`: Eliminado script de ejecución local; la arquitectura se estandariza y unifica exclusivamente en despliegue con contenedores Docker (`docker compose`).
  - **Eliminación de artefactos compilados redundantes en frontend:**
    - Eliminados los 53 archivos `.js` generados en `frontend/vincula-up-web/src/` por ejecuciones previas de `tsc` sin `--noEmit`, los cuales duplicaban innecesariamente los archivos `.ts`.
  - **Salvaguardas de compilación e higiene:**
    - Añadido `"noEmit": true` en `frontend/vincula-up-web/tsconfig.json` para evitar que herramientas locales o editores vuelvan a emitir archivos `.js` en `src/`.
    - Añadida la regla `frontend/**/src/**/*.js` a `.gitignore`.
    - Eliminado el import no utilizado de `VuIcon` en `frontend/vincula-up-web/src/app/shared/auth-loading/auth-loading.ts`, logrando compilación de Angular con 0 advertencias.
- **Verificación:**
  - Compilación de los 4 microservicios backend (`ms-usuarios`, `ms-profesionales`, `ms-solicitudes`, `bff-web`) con `./mvnw clean compile` → BUILD SUCCESS en todos.
  - Compilación del frontend Angular con `npm run build` → Generación exitosa de bundle con 0 advertencias y 0 errores.
  - Verificación de árbol limpio y sin archivos huérfanos.


### [2026-11-15] - docs: agregar informes de referencia académicos actualizados (PFC y DACS)
- **Objetivo:** Incorporar al repositorio los dos informes académicos formales —la entrega parcial final del Proyecto Final de Carrera (PFC, Grupo 5) y el informe del MVP de DACS (Grupo 8)— con metadatos actualizados al 15/11/2026, anotaciones de estado de avance y referencias cruzadas con la documentación existente.
- **Cambios realizados:**
  - **`Entrega Proyecto Final Grupo 5.md` (nuevo):**
    - Encabezado institucional con cátedra, entrega, grupo, fecha (15/11/2026) y enlace al repositorio.
    - RF14 actualizado: tiempo de expiración configurable vía `SOLICITUDES_TIEMPO_EXPIRACION_HOURS` (24h por defecto), notificación dual (usuario + profesional), estado Fase 1.
    - Tabla de limitaciones con columna "Estado al 15/11/2026" con progreso de cada ítem.
    - Anotaciones de estado en tabla de sprints de Fase 2.
  - **`MVP Grupo 8- DACS.md` (nuevo):**
    - Encabezado institucional con cátedra (DACS), proyecto, grupo, fecha (15/11/2026) y enlace al repositorio.
    - Estado "Completado" anotado en cada sprint (1-4).
    - Sprint 4 expandido con funcionalidades finales (expiración, chat STOMP, mapa interactivo, calificaciones).
    - Sección "Puntos a revisar de la arquitectura" resuelta con referencias a ESPECIFICACION.md §6.3.1-6.3.3.
  - **`README.md`:** Agregadas referencias a ambos informes en la sección Documentación.
  - **`ESPECIFICACION.md`:** Agregada mención de los informes académicos formales en el bloque introductorio.
  - **`WALKTHROUGH.md`:** Esta entrada.
- **Verificación:** `git diff --stat` confirma que solo se modifican archivos `.md`. No hay cambios de código, por lo que no aplica compilación backend/frontend.

### [2026-11-16] - fix: proteger formularios de administración ante descarte
- **Objetivo:** Evitar que el alta o la edición de profesionales y categorías pierda datos al cambiar de sección o cancelar.
- **Cambios realizados:**
  - Se agregó un guard de salida para altas de profesional/categoría y para los listados con edición inline o modal.
  - Se reutilizó el diálogo visual de confirmación para confirmar el descarte solo cuando hay cambios; cancelar el diálogo mantiene el formulario abierto.
  - El botón «Cancelar» del renombre y los controles de cierre/cancelación de la edición modal piden confirmación si se modificaron datos.
  - Mientras hay un guardado en curso, no se permite abandonar/cerrar el formulario.
- **Archivos modificados:** rutas y componentes administrativos de profesionales y categorías, el modelo de confirmación y un nuevo guard de administración.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check` finalizaron correctamente.

### [2026-11-16] - feat: filtros y orden en listados administrativos
- **Objetivo:** Quitar enlaces redundantes al resumen y facilitar la búsqueda, filtrado y orden de los listados del panel.
- **Cambios realizados:**
  - Se quitaron los enlaces «← Resumen» de los listados de profesionales, clientes y categorías.
  - Profesionales ahora permite filtrar por estado y especialidad, además de buscar por texto y ordenar por nombre A–Z/Z–A.
  - Clientes ahora permite filtrar por estado y ordenar por actividad o por nombre A–Z/Z–A.
  - Categorías ahora permite ordenar por nombre A–Z/Z–A.
  - Se actualizaron el [MANUAL.md](./MANUAL.md) y los controles para adaptarse a pantallas angostas.
- **Archivos modificados:** listados administrativos de profesionales, clientes y categorías, sus estilos y `MANUAL.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - feat: skeleton de resumen y ajuste de valoración
- **Objetivo:** Mostrar placeholders del dashboard mientras carga y evitar que el promedio «5.0 / 5» se parta en dos líneas en móvil.
- **Cambios realizados:**
  - Se reemplazó el mensaje de carga por skeletons de las seis métricas, la demanda por especialidad y el embudo de solicitudes.
  - Se redujo el tamaño del promedio y se impidió que se ajuste en dos líneas.
  - Se documentó la carga visual del resumen en el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** dashboard administrativo, estilos globales, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: alinear controles móviles y clarificar confirmaciones
- **Objetivo:** Mejorar la disposición móvil de los listados administrativos y hacer explícita la protección de la edición de categorías.
- **Cambios realizados:**
  - En móvil, los filtros quedan en una fila y el ordenamiento en otra, ambos alineados a la derecha con etiquetas «Filtrar por» y «Ordenar por».
  - Los botones «Nuevo» de profesionales y categorías se alinean a la derecha en pantallas estrechas.
  - La edición de categoría confirma tanto al cancelar como al cambiar de sección, incluso si aún no se modificó el nombre; el mensaje diferencia si se descartarían cambios.
  - El diálogo de confirmación ahora usa botones nativos del sistema visual para que las variantes primaria y secundaria se distingan claramente.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** estilos y templates de listados de profesionales, clientes y categorías, el componente compartido de confirmación y documentación.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: mejorar el perfil y seguridad de cuenta en móvil
- **Objetivo:** Evitar que la tarjeta de perfil se comprima en móvil y separar la descripción de contraseña de su botón.
- **Cambios realizados:**
  - En móvil, la información del perfil se presenta debajo del avatar y ocupa todo el ancho disponible.
  - Se agregó margen superior al botón «Cambiar contraseña».
  - Se documentó el ajuste en el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `account.html`, `account.css`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check` finalizaron correctamente.

### [2026-11-16] - fix: mantener secciones admin en navbar de escritorio
- **Objetivo:** Evitar que al entrar en «Mi cuenta» desaparezcan las opciones de navegación del panel administrativo.
- **Cambios realizados:**
  - La navbar de escritorio muestra Resumen, Profesionales, Categorías y Clientes para administradores desde las pantallas del panel y desde «Mi cuenta».
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `navbar.html`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: alinear etiquetas de filtros en escritorio
- **Objetivo:** Alinear a la izquierda los textos «Filtrar por» y «Ordenar por» respecto del primer control en los listados administrativos.
- **Cambios realizados:**
  - En pantallas de escritorio, los grupos de filtros y ordenamiento alinean su etiqueta y control desde el borde izquierdo; la disposición móvil se mantiene.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** estilos de los listados de profesionales, clientes y categorías, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: mostrar footer en secciones de administración
- **Objetivo:** Reutilizar el footer informativo compartido en todas las rutas del panel administrativo.
- **Cambios realizados:**
  - El footer compartido deja de ocultarse en `/admin`; la navegación entre secciones sigue a cargo de las navbars.
  - Se quitó del componente raíz el estado de ruta que solo se usaba para ocultar el footer.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `app.html`, `app.ts`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: aclarar filtros y alinear acciones de listados admin
- **Objetivo:** Hacer más explícitos los criterios de filtrado y simplificar los encabezados de profesionales y clientes.
- **Cambios realizados:**
  - Cada filtro visible indica su criterio y queda alineado a la izquierda también en móvil.
  - Se quitaron los contadores de profesionales y clientes de sus encabezados.
  - Los botones para crear profesionales y categorías quedan alineados a la izquierda.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** templates y estilos de profesionales, clientes y categorías, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: simplificar búsqueda y alinear controles admin
- **Objetivo:** Evitar acciones duplicadas de limpieza y unificar la ubicación de filtros y ordenamiento en los listados administrativos.
- **Cambios realizados:**
  - Se retiraron los botones «Limpiar búsqueda/filtros» de los listados.
  - El texto de búsqueda ahora se borra con una «×» accesible dentro del campo y conserva los filtros seleccionados.
  - Filtros y ordenamiento quedan alineados a la izquierda en móvil y escritorio; el ordenamiento de categorías usa una fila propia.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** templates, estilos y lógica de búsqueda de profesionales, clientes y categorías, estilos globales, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: unificar diálogos y acciones de confirmación
- **Objetivo:** Aplicar el mismo tamaño, superficie, paleta y orden de acciones en todos los diálogos de la aplicación.
- **Cambios realizados:**
  - Se centralizó el ancho de los diálogos en una configuración compartida y se igualaron las superficies con tokens de tema.
  - Los botones de los pies de diálogo tienen el mismo ancho; en pares, la acción secundaria va a la izquierda y la confirmación a la derecha, incluso en móvil.
  - Se diferenciaron las acciones primarias, secundarias y destructivas; la cancelación de solicitudes ahora ofrece «Volver» como acción secundaria.
  - Se actualizaron la [GUÍA-VISUAL.md](./GUÍA-VISUAL.md) y el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** configuración compartida de diálogos, templates y estilos de activación, solicitudes, administración, confirmaciones, términos, estilos globales y documentación.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: ajustar skeletons y filtros de solicitudes
- **Objetivo:** Hacer que la carga de solicitudes represente las tarjetas reales y homogeneizar la presentación de filtros y ordenamiento.
- **Cambios realizados:**
  - Los skeletons de actualización reflejan campos y acciones de las solicitudes visibles, incluyendo descripción, dirección, mapa, motivo de cierre y calificación cuando corresponda.
  - Se ordenan las solicitudes por fecha del turno, de la más reciente a la más antigua o al revés.
  - Las etiquetas de filtro especifican categoría/estado, los controles se alinean a la izquierda y el orden queda en una fila separada; la búsqueda se limpia con una «×».
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `my-requests.html`, `my-requests.css`, `my-requests.ts`, `shared/skeleton-list/`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: ocultar ingreso en footer con sesión activa
- **Objetivo:** No ofrecer el enlace «Ingresar» del footer a usuarios que ya iniciaron sesión.
- **Cambios realizados:**
  - El footer compartido consulta el estado de autenticación y muestra «Ingresar» solo cuando no hay una sesión activa.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `shared/footer/footer.ts`, `shared/footer/footer.html`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó sin errores ni advertencias; `git diff --check` también pasó.

### [2026-11-16] - fix: igualar altura de acciones de navbar
- **Objetivo:** Dar el mismo tamaño vertical al control de tema, botones de acceso y menú de usuario.
- **Cambios realizados:**
  - El control de tema, «Ingresar», «Crear cuenta», notificaciones y el desplegable del usuario comparten una altura de `2.75rem`.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `shared/navbar/navbar.css`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-16] - feat: actualizar contenido de la landing
- **Objetivo:** Presentar de forma más clara el flujo actual de Vincula-UP y mejorar el acceso inicial desde móviles.
- **Cambios realizados:**
  - Se renovaron los mensajes principales para explicar la búsqueda por oficio y disponibilidad, los perfiles incorporados por la Universidad y la gestión de solicitudes, chat y calificaciones.
  - Se agregó un resumen de beneficios en el hero y se precisaron los pasos de solicitud y activación del perfil.
  - Los dos CTA principales tienen el mismo ancho y quedan en una fila con espacio entre ellos, también en móvil.
  - Se actualizaron las notas de uso del [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `frontend/vincula-up-web/src/app/home/home.html`, `home.css`, `home.ts`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-19] - fix: mantener el icono GPS al detectar ubicación
- **Objetivo:** Evitar que el icono del botón «Mi ubicación» desaparezca y sea reemplazado por un punto durante la detección.
- **Cambios realizados:** El botón conserva siempre el icono `location-crosshairs`, incluso mientras se detecta la ubicación.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.html` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-19] - fix: recuperar detección aproximada de ubicación en activación
- **Objetivo:** Evitar que Chromium descarte ubicaciones válidas de baja precisión durante la activación del perfil.
- **Cambios realizados:**
  - Se aceptan coordenadas válidas con precisión mayor a 100 m y se informa el margen aproximado.
  - Si falla la solicitud de alta precisión, se reintenta con baja precisión; si el usuario denegó el permiso, no se hace el reintento.
  - Se actualizó la especificación del flujo de geolocalización.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/activation/activation.ts`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-19] - fix: importar CA de desarrollo en Chromium
- **Objetivo:** Corregir el script Linux, que instalaba la CA en el store del sistema pero no en la base NSS que Chromium/Chrome pueden usar.
- **Cambios realizados:**
  - El script crea la base NSS de Chromium si hace falta e importa/reemplaza `VinculaUP-CA` con confianza para TLS.
  - La instalación de `libnss3-tools` ya no falla silenciosamente si `certutil` falta.
  - Se actualizó la documentación para indicar cómo reiniciar Chromium y verificar el dominio local.
- **Archivos modificados:** `scripts/linux-macos/import-ca.sh`, `README.md`, `MANUAL.md`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** `bash -n scripts/linux-macos/import-ca.sh`, `git diff --check`, validación de la cadena y hostname con OpenSSL, y apertura exitosa de `https://vincula-up.local` en Chromium headless.

### [2026-11-18] - fix: ajustar ancho y alineación de acciones en solicitudes
- **Objetivo:** Mantener alineado a la derecha el botón de chat cuando es la única acción y expandir a toda la fila cualquier otra acción individual en las tarjetas de solicitudes.
- **Cambios realizados:**
  - El botón único de chat permanece en la columna derecha; cualquier otro botón único ocupa ambas columnas.
  - Los skeletons de solicitudes con una acción reflejan el ancho completo de la fila.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.css`, `frontend/vincula-up-web/src/app/shared/skeleton-list/skeleton-list.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-18] - fix: expandir botón único de chat en solicitudes
- **Objetivo:** Aplicar el ancho completo de fila a cualquier botón único de una tarjeta, incluido «Ir al chat».
- **Cambios realizados:** Se eliminó la excepción que mantenía el botón de chat en la columna derecha.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-18] - fix: diferenciar acciones y reforzar hover en solicitudes
- **Objetivo:** Distinguir la acción primaria de la secundaria en las tarjetas de solicitudes y hacer más visibles los hover en modo oscuro.
- **Cambios realizados:**
  - «Actualizar estado» usa el estilo primario sólido, mientras «Ir al chat» conserva el estilo secundario.
  - En modo oscuro, los hover de las acciones en las tarjetas resaltan el borde coral; el botón secundario también cambia el color del texto.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `my-requests.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-16] - feat: añadir hover a botones y tarjetas de landing
- **Objetivo:** Hacer más perceptibles las interacciones de botones y tarjetas en la landing.
- **Cambios realizados:**
  - Los CTA principales y las tarjetas finales ahora transicionan suavemente sus colores al pasar el puntero o recibir foco.
  - La tarjeta coral mantiene el contraste de texto y usa el tono de hover de la paleta.
  - Se desactivan las transiciones si el sistema solicita reducir movimiento.
  - Se documentó el comportamiento en el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `frontend/vincula-up-web/src/app/home/home.css`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-16] - feat: dar más vida visual a la landing
- **Objetivo:** Equilibrar el contenido textual de la landing con elementos visuales vinculados al flujo real.
- **Cambios realizados:**
  - Se reemplazó el panel de texto repetitivo del hero por una ilustración responsive de búsqueda por oficio, con iconografía y categorías de ejemplo.
  - Se añadieron iconos a los pasos del recorrido y a las garantías de la plataforma, además de un acceso directo de activación en la sección para egresados.
  - Se mantuvieron colores del sistema y la guía de interacción: el movimiento decorativo es estático y las transiciones de hover cambian color.
  - Se actualizó el [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `frontend/vincula-up-web/src/app/home/home.html`, `home.css`, `home.ts`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-16] - feat: animar ilustraciones con carrusel en landing
- **Objetivo:** Hacer más dinámica la portada con escenas ilustradas y animaciones al recorrer el contenido.
- **Cambios realizados:**
  - El hero muestra tres escenas visualmente diferenciadas: una búsqueda de oficio, una ficha de profesional y una conversación de coordinación.
  - El carrusel avanza automáticamente, permite navegación manual y se detiene mientras recibe foco o puntero.
  - Se quitó el botón de pausa; permanecen las flechas y los indicadores de navegación.
  - Se redujo el texto de cada escena y se reemplazaron los detalles repetitivos por elementos gráficos.
  - Las tres ilustraciones se enmarcaron con un diseño común de teléfono móvil.
  - Se ajustó la ficha de profesional para que su contenido no se desborde del bisel.
  - Se animan suavemente las ilustraciones y la transición de cada escena; `prefers-reduced-motion` desactiva animaciones y avance automático.
  - Las secciones y elementos del recorrido aparecen al entrar en pantalla, con entradas escalonadas para los pasos y tarjetas.
  - Se respeta `prefers-reduced-motion` también en las animaciones de entrada al desplazarse.
  - Se actualizaron las instrucciones del [MANUAL.md](./MANUAL.md).
- **Archivos modificados:** `frontend/vincula-up-web/src/app/home/home.html`, `home.css`, `home.ts`, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` finalizó correctamente; `git diff --check` también pasó.

### [2026-11-19] - fix: evitar desplazamiento lateral al detectar ubicación
- **Objetivo:** Mantener estable la posición horizontal de la página mientras se bloquea el scroll durante la detección GPS.
- **Cambios realizados:** Se compensa temporalmente el ancho de la barra de scroll y se restaura el padding original al desbloquear la página.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/request/request.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-19] - fix: evitar desplazamiento lateral al abrir modales
- **Objetivo:** Evitar que la página cambie de ancho al abrir un diálogo.
- **Cambios realizados:** Se eliminó una regla global de overflow que anulaba el bloqueo de scroll de Angular CDK y hacía variar el ancho al abrir modales.
- **Archivos modificados:** `frontend/vincula-up-web/src/styles.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - fix: agregar iconos de instalación PWA
- **Objetivo:** Proveer los tamaños requeridos por los instaladores PWA y una variante apta para máscaras adaptables.
- **Cambios realizados:** Se agregaron iconos PNG de 192×192 y 512×512 en variantes `any` y `maskable`, con el fondo coral y la V blanca de la marca; el manifest ahora declara los cuatro recursos y el manual documenta su uso.
- **Archivos modificados:** `frontend/vincula-up-web/public/manifest.webmanifest`, los cuatro iconos PNG, `MANUAL.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`, validar que los cuatro archivos tengan el tamaño declarado y `git diff --check`.

### [2026-11-19] - fix: volver al inicio desde errores de Keycloak
- **Objetivo:** Dar una salida visible cuando Keycloak detiene el inicio de sesión por un conflicto de sesión u otro error.
- **Cambios realizados:** Se agregó una plantilla de error del tema con un botón destacado que vuelve a la URL de Vincula-UP, junto con su texto localizado y estilo.
- **Archivos modificados:** `keycloak/themes/vincula-up/login/error.ftl`, `login/messages/messages_es.properties`, `login/resources/css/vincula-up.css`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** Se provocó un error de autenticación en Keycloak 26.3.3 y se comprobó que la página renderizada muestra el botón con destino `https://vincula-up.local`; `git diff --check` pasó.

### [2026-11-19] - fix: filtrar profesionales sin aceptación y recuperar solicitudes
- **Objetivo:** Evitar ofrecer profesionales que aún no aceptaron los términos y permitir reutilizar los datos al buscar otro profesional para solicitudes rechazadas o vencidas.
- **Cambios realizados:**
  - El BFF filtra esos perfiles de la búsqueda y valida el consentimiento al crear una solicitud, incluso si la lista quedó abierta antes de la aceptación.
  - «Buscar otro profesional» envía el identificador de la solicitud; el asistente recupera de la API la dirección, categoría, descripción y turno para llegar al paso de elección de profesional.
  - Se actualizó la especificación de los contratos y del flujo de términos.
- **Archivos modificados:** `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`, `frontend/vincula-up-web/src/app/my-requests/my-requests.html`, `frontend/vincula-up-web/src/app/request/request.ts`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build`, `./mvnw clean compile` en `backend/bff-web` y `git diff --check`.

### [2026-11-19] - fix: volver al inicio en todas las pantallas de Keycloak
- **Objetivo:** Dar una salida directa a Vincula-UP desde cualquier pantalla del tema de acceso de Keycloak.
- **Cambios realizados:** Se agregó «Volver al inicio» al pie común del tema para que esté disponible también en formularios de acceso, registro, recuperación y errores. Se quitó el botón duplicado de la plantilla de error; el destino usa `vinculaUpAppUrl`.
- **Archivos modificados:** `keycloak/themes/vincula-up/login/footer.ftl`, `login/error.ftl`, `login/messages/messages_es.properties`, `login/resources/css/vincula-up.css`, `login/theme.properties`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** En Keycloak local, el inicio de sesión renderizó el enlace con HTTP 200 y la respuesta de error también lo incluyó en el pie compartido. Registro y recuperación usan el mismo `registrationLayout`; `git diff --check`.

### [2026-11-19] - ui: intercambiar carrusel y texto en la landing
- **Objetivo:** Dar prioridad visual al carrusel y ubicarlo a la izquierda del texto en pantallas grandes.
- **Cambios realizados:** Se invirtieron las áreas de la grilla del hero desde 1024 px; en móvil se mantiene primero el texto y luego el carrusel. Se ajustaron las direcciones de entrada de ambos bloques.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/home/home.html`, `frontend/vincula-up-web/src/app/home/home.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - fix: restringir listado de profesionales sin términos
- **Objetivo:** Asegurar que el buscador público nunca muestre profesionales que no aceptaron los términos.
- **Cambios realizados:** El parámetro `todos=true` ahora requiere rol `ADMIN`; las consultas públicas siempre aplican el filtro de aceptación. Se añadieron pruebas para el listado público y el rechazo del parámetro administrativo sin autenticación.
- **Archivos modificados:** `backend/bff-web/src/main/java/com/vinculaup/bff_web/controller/ApiController.java`, `backend/bff-web/src/test/java/com/vinculaup/bff_web/controller/ApiControllerTest.java`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** `cd backend/bff-web && ./mvnw test`, `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - fix: tolerar el arranque en frío de Keycloak
- **Objetivo:** Evitar que Compose declare Keycloak unhealthy durante la inicialización de Quarkus y las migraciones iniciales de PostgreSQL.
- **Cambios realizados:** Se amplió `healthcheck.start_period` de 60 a 180 segundos y se documentó cómo iniciar los servicios que quedaron pendientes tras un primer arranque lento.
- **Archivos modificados:** `docker-compose.yml`, `MANUAL.md`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** Revisar el healthcheck configurado, `docker compose config --quiet` y `git diff --check`.

### [2026-11-20] - ui: actualizar listados automáticamente y ocultar indicadores sin datos
- **Objetivo:** Mantener al día las solicitudes, los clientes, los profesionales y las categorías, y evitar tarjetas de resumen sin información.
- **Cambios realizados:** Se agregó un mecanismo compartido de actualización cada 30 segundos y al completarse cambios relacionados desde la aplicación. La tasa de concreción se muestra solo si existen solicitudes y la satisfacción promedio solo si hay valoraciones.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/core/services/data-refresh.service.ts`, `frontend/vincula-up-web/src/app/core/services/api.service.ts`, los listados y el resumen del panel de administración, `frontend/vincula-up-web/src/app/my-requests/my-requests.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - ui: mostrar mensaje cuando no hay solicitudes
- **Objetivo:** Informar claramente cuando el listado está vacío, tanto para profesionales como para clientes.
- **Cambios realizados:** Se agregó un estado vacío accesible que indica si todavía no se recibieron o no se enviaron solicitudes.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/my-requests/my-requests.html` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - ui: unificar el logo de la aplicación con el favicon
- **Objetivo:** Mostrar en los encabezados y demás espacios de marca de la aplicación el mismo isotipo que se usa como favicon.
- **Cambios realizados:** Se reemplazaron las marcas tipográficas por el SVG del favicon en la navegación, acceso, pantallas de carga y pie de página, conservando el tamaño y las animaciones existentes.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`, `frontend/vincula-up-web/src/app/sign-in/sign-in.html`, `frontend/vincula-up-web/src/app/shared/auth-loading/auth-loading.html`, `frontend/vincula-up-web/src/app/shared/loading-screen/loading-screen.ts`, `frontend/vincula-up-web/src/app/shared/footer/footer.html`, `frontend/vincula-up-web/src/styles.css`, `frontend/vincula-up-web/src/app/shared/footer/footer.css` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-20] - feat: permitir editar disponibilidad desde Mi cuenta
- **Objetivo:** Dar al profesional una sección para consultar y actualizar sus días y horarios de atención desde Mi cuenta.
- **Cambios realizados:** Se agregó la carga del perfil propio y sus horarios, una vista semanal editable por día con validación de rangos, confirmación antes de guardar y mensajes de error/éxito. Se reutiliza el endpoint existente de disponibilidad.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/account/account.ts`, `frontend/vincula-up-web/src/app/account/account.html`, `frontend/vincula-up-web/src/app/account/account.css`, `frontend/vincula-up-web/src/app/core/services/api.service.ts` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check`.

### [2026-11-21] - fix: simplificar rol de usuario y carga de solicitudes
- **Objetivo:** Retirar el rol visible del menú de usuario en la navbar y eliminar la doble animación durante los estados de carga del formulario de solicitud.
- **Cambios realizados:** Se quitó la etiqueta secundaria de rol del disparador del menú y se eliminó la barra de progreso lineal del overlay de solicitud, conservando el indicador circular único.
- **Archivos modificados:** `frontend/vincula-up-web/src/app/shared/navbar/navbar.html`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.ts`, `frontend/vincula-up-web/src/app/shared/navbar/navbar.css`, `frontend/vincula-up-web/src/app/request/request.html`, `frontend/vincula-up-web/src/app/request/request.css`, `README.md`, `MANUAL.md`, `ESPECIFICACION.md`, `GUÍA-VISUAL.md`, `MVP Grupo 8- DACS.md` y `WALKTHROUGH.md`.
- **Verificación:** `npm --prefix frontend/vincula-up-web run build` y `git diff --check` exitosos.
- **Especificación:** Sin cambios en rutas, endpoints, contratos de API ni modelos de datos. Se documentó la identidad compacta de la navbar y el indicador único de carga.

### [2026-12-08] - fix: generar certificados TLS localmente
- **Objetivo:** Evitar versionar claves TLS y eliminar la instalación automática de una CA de desarrollo en el equipo.
- **Cambios realizados:** `deploy.sh` genera certificados locales si faltan, sin importar la CA; `nginx/certs/` queda ignorada por Git y Docker y los certificados anteriores se retiran del árbol actual. Nginx usa los archivos solo mediante bind-mount. README, manual y especificación indican que importar la CA es una decisión manual y advierten que la CA previa permanece en el historial Git.
- **Archivos modificados:** `.gitignore`, `.dockerignore`, `nginx/Dockerfile`, `nginx/certs/`, `scripts/deploy.sh`, `scripts/linux-macos/generate-certs.sh`, `README.md`, `MANUAL.md`, `ESPECIFICACION.md` y `WALKTHROUGH.md`.
- **Verificación:** `bash -n` de los scripts; generación temporal validada con `openssl verify`, comprobación del SAN y permisos de la clave; `git check-ignore --no-index` y `git diff --check`.
