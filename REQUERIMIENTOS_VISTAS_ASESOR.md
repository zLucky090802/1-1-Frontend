# Requerimientos de vistas del asesor — MVP

## Objetivo

Definir las pantallas necesarias para que un asesor pueda presentarse en la plataforma, administrar su disponibilidad y reservas, atender a sus clientes y dar seguimiento a sus asesorías. El producto permite asesorías de distintas profesiones y temas. Este alcance no incluye todavía la publicación de servicios, paquetes ni planes comerciales.

Este documento describe requisitos de diseño y comportamiento de interfaz. No presupone conexión a backend; los prototipos pueden usar datos ficticios, siempre que los estados y recorridos queden representados.

## Navegación sugerida

Navegación principal: **Inicio · Agenda · Clientes · Chat · Perfil**. Las solicitudes de reserva y las notificaciones pueden entrar desde Inicio y desde un indicador de pendientes. Los detalles se abren desde sus respectivas listas.

## 1. Inicio / Panel del asesor

**Propósito:** ayudar al asesor a identificar rápidamente qué debe atender y abrir sus tareas frecuentes.

**Debe mostrar**
- Saludo, nombre y avatar del asesor.
- Próxima sesión: cliente, fecha, hora, duración y estado.
- Solicitudes de reserva pendientes y mensajes sin leer.
- Resumen breve de sesiones del día o la semana.
- Estado del perfil público (por ejemplo, completo o pendiente de completar).

**Acciones:** abrir detalle de sesión, responder una solicitud, ir a conversaciones, consultar agenda y completar perfil.

**Estados a diseñar:** día sin sesiones; sin solicitudes; varias tareas pendientes; carga/error de contenido.

## 2. Perfil profesional

**Propósito:** crear y actualizar la información que ve el asesorado al buscar y abrir el perfil del asesor.

**Debe permitir editar**
- Foto, nombre público y profesión/rol.
- Categoría principal y especialidades o temas de asesoría.
- Presentación, experiencia y credenciales relevantes.
- Idiomas de atención y modalidad disponible (por ejemplo, virtual o presencial, si aplica al MVP).
- Precio y duración de la asesoría, si se mostrarán al cliente desde el MVP.

**Debe mostrar:** vista previa del perfil público y campos obligatorios/incompletos.

**Acciones:** guardar cambios, descartar cambios y abrir vista previa.

**Estados a diseñar:** perfil nuevo/incompleto, edición, cambios guardados y validación de campos.

## 3. Disponibilidad

**Propósito:** definir qué horarios se pueden ofrecer al cliente al reservar.

**Debe mostrar:** calendario semanal o mensual, zona horaria, horarios disponibles por día y sesiones ya ocupadas.

**Debe permitir:** agregar o quitar bloques de disponibilidad; configurar duración o intervalo entre sesiones si corresponde; bloquear un día o rango de fechas.

**Requisitos de diseño:** distinguir visualmente disponibilidad, reserva confirmada y horario bloqueado. Mostrar una confirmación antes de retirar un horario que ya tenga una reserva.

**Estados a diseñar:** sin disponibilidad configurada, semana con horarios, día no disponible y conflicto con una reserva existente.

## 4. Agenda y solicitudes de reserva

**Propósito:** consultar sesiones y decidir qué hacer con las solicitudes recibidas.

**Debe mostrar:** calendario o lista con fecha, hora, cliente, tema, duración, modalidad y estado. Incluir filtros simples como próximas, pendientes, completadas y canceladas.

**Acciones:** abrir detalle; aceptar o rechazar solicitudes si la reserva requiere aprobación; cancelar o proponer cambio de horario para sesiones confirmadas, según las reglas del producto.

**Requisitos:** solicitar motivo cuando se rechaza o cancela; advertir al asesor si la acción afecta una reserva confirmada.

**Estados a diseñar:** agenda vacía, solicitud pendiente, sesión confirmada, cancelada y día con varias sesiones.

## 5. Detalle de sesión

**Propósito:** preparar, realizar y cerrar una asesoría concreta.

**Debe mostrar:** nombre y datos básicos del cliente, tema/motivo, fecha, hora y zona horaria, duración, modalidad, estado, notas previas y accesos a chat y materiales relacionados.

**Acciones:** aceptar/rechazar si está pendiente; iniciar o abrir la sesión cuando corresponda; marcar como completada; cancelar o proponer reprogramación según política.

**Requisitos:** dejar claro el estado y la siguiente acción disponible. Si hay videollamada, incluir acceso y estado de disponibilidad del enlace; si es otra modalidad, mostrar instrucciones pertinentes.

**Estados a diseñar:** pendiente, próxima, en curso, completada, cancelada y cliente ausente.

## 6. Clientes y detalle del cliente

**Propósito:** encontrar clientes con los que el asesor ya tiene una relación de asesoría y dar continuidad.

**Lista de clientes:** nombre, avatar, próxima sesión o fecha de última interacción, y acceso al chat.

**Detalle del cliente:** historial de sesiones, notas relevantes para la asesoría, tareas/planes asignados y recursos compartidos. Evitar incluir datos sensibles que no sean necesarios para prestar el servicio.

**Acciones:** abrir una sesión pasada o futura, ir al chat y revisar el progreso de tareas.

**Estados a diseñar:** sin clientes, lista, búsqueda sin coincidencias y cliente sin sesiones futuras.

## 7. Chat

**Propósito:** permitir coordinación y seguimiento entre asesor y cliente.

**Lista de conversaciones:** cliente, último mensaje, hora/fecha y estado de lectura.

**Conversación:** historial de mensajes, campo para escribir, envío y estados básicos del mensaje. Mostrar el contexto de la próxima sesión cuando exista.

**Acciones:** enviar texto y abrir perfil/detalle del cliente o sesión relacionada. Adjuntos solo si se definen como necesarios para el MVP; los materiales estructurados pueden compartirse desde Planes y recursos.

**Estados a diseñar:** bandeja vacía, conversación sin mensajes, mensaje nuevo y fallo de envío.

## 8. Planes, tareas y recursos

**Propósito:** preparar el contenido de seguimiento que el asesorado ve en sus pantallas de planes y detalles de tarea.

**Debe permitir crear/editar:** título, descripción, pasos, fechas o vencimiento, estado y cliente destinatario. Debe permitir incluir texto y asociar archivos o videos; si el soporte real de esos archivos se implementa después, diseñar igualmente el estado de recurso adjunto y su vista para el cliente.

**Debe mostrar:** tareas activas y completadas, cliente asignado y progreso reportado por el cliente.

**Acciones:** crear, guardar, editar, asignar o retirar una tarea; abrir la vista de detalle.

**Estados a diseñar:** sin tareas, borrador, activa, completada y recurso que no pudo cargarse.

## 9. Reseñas: dejar y consultar

**Propósito:** permitir que el asesorado comparta su experiencia después de una sesión y que el asesor consulte las reseñas recibidas.

**Flujo del asesorado:**
- Mostrar la acción **Dejar reseña** cuando una sesión figure como completada, desde el detalle o el historial de esa sesión. La invitación puede aparecer también al finalizar, pero debe poder omitirse y retomarse después.
- Permitir una calificación obligatoria de 1 a 5 estrellas y un comentario opcional. Antes de enviar, mostrar a qué asesor y sesión corresponde.
- Permitir una reseña por sesión completada. Después de enviarla, mostrar confirmación y permitir consultar o editar esa reseña desde el detalle de la sesión; no crear duplicados.
- No solicitar reseñas para sesiones pendientes, canceladas o no realizadas.

**Manejo de la reseña:**
- Al enviarse, asociarla al asesor y a la sesión completada, marcarla como verificada y actualizar el promedio y el total de reseñas del perfil público.
- Mostrarla en el perfil público del asesor con calificación, comentario, fecha y nombre/avatar público del asesorado, respetando el nombre que la persona usa en la app.
- El asesor puede consultar sus reseñas y el promedio desde **Reseñas recibidas**. En el MVP no puede editar ni eliminar una reseña; se puede ofrecer **Reportar reseña** para solicitar revisión por soporte.
- No ocultar automáticamente calificaciones bajas. Si se reporta una reseña, indicar que está pendiente de revisión; la gestión y moderación pueden resolverse manualmente al inicio.

**Debe mostrar en el apartado del asesor:** promedio de calificación, número de reseñas, distribución simple por estrellas y una lista ordenada de reseñas con calificación, comentario y fecha cuando estén disponibles.

**Estados a diseñar:** invitación a reseñar; formulario vacío e incompleto; envío confirmado; reseña ya enviada con opción de editar; sin reseñas recibidas; una reseña; lista extensa; reseña reportada/en revisión.

## 10. Notificaciones

**Propósito:** avisar sobre eventos que requieren atención del asesor.

**Tipos prioritarios:** nueva solicitud, reserva aceptada o cancelada, recordatorio de sesión, mensaje nuevo y tarea completada/actualizada por el cliente.

**Debe mostrar:** mensaje, momento y estado leído/no leído. Al tocar una notificación, abrir la pantalla relacionada.

**Estados a diseñar:** bandeja vacía, notificaciones nuevas y notificaciones anteriores.

## 11. Cuenta y preferencias

**Propósito:** administrar los datos de acceso y preferencias básicas del asesor.

**Debe incluir:** datos personales, idioma, zona horaria, preferencias de notificación, políticas y cierre de sesión. La edición de perfil profesional debe enlazarse desde aquí o desde el panel.

**Pagos al asesor:** incluir configuración de cobro únicamente si el MVP pagará a los asesores desde la plataforma. Si las liquidaciones se resolverán manualmente al inicio, no hace falta diseñar ese flujo todavía.

## Requisitos transversales para los diseños

- Mantener consistencia con la identidad visual ya usada en el apartado del asesorado y diferenciar con claridad los estados y acciones del asesor.
- Diseñar estados vacíos, confirmaciones y errores principales, no solo la pantalla con datos.
- Mostrar fechas y horas con una zona horaria explícita o comprensible para ambas partes.
- Usar etiquetas de estado consistentes entre Inicio, Agenda y Detalle de sesión.
- Diseñar primero móvil; considerar cómo se adapta el calendario y las listas a pantallas amplias.
- Usar contenido de ejemplo de profesiones variadas para que los componentes no queden ligados a nutrición, bienestar u otra única categoría.

## Recorrido mínimo que deben cubrir los prototipos

**Completar perfil → configurar disponibilidad → recibir/gestionar solicitud → consultar detalle y atender sesión → compartir seguimiento → revisar progreso y reseña.**

## Prioridad de diseño

**Imprescindibles para el flujo principal:** Inicio, Perfil profesional, Disponibilidad, Agenda/solicitudes, Detalle de sesión, Clientes, Chat y Planes/tareas/recursos.

**Pueden ser versiones sencillas en el primer diseño:** Reseñas, Notificaciones y Cuenta/preferencias. Deben tener un lugar en la navegación, pero no necesitan herramientas avanzadas.

## Fuera del alcance actual

Publicación de servicios independientes, paquetes, planes comerciales, promociones, analítica avanzada y herramientas de CRM. Se pueden considerar en una fase futura.
