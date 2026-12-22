# IngeArt

El proyecto ocupa tres repositorios Git. La raíz coordina la publicación y guarda
las revisiones de los dos submódulos. `Front_Ingear/` contiene la PWA React,
TypeScript y Vite. `API_Ingear/` contiene la API FastAPI, SQLAlchemy y PostgreSQL.
Trabaja desde el repositorio que contiene el cambio.

## Dónde empezar

| Tema | Punto de entrada |
| --- | --- |
| Cotizador y reglas comerciales | `Front_Ingear/src/features/cotizador/` y `API_Ingear/app/services/cotizacion_amounts.py` |
| Guardado, versiones y aprobación | `API_Ingear/app/api/v1/endpoints/cotizacion.py` y `API_Ingear/app/schemas/cotizacion.py` |
| Búsqueda y caché de productos | `Front_Ingear/src/hooks/useProductosCache.ts`, `Front_Ingear/src/lib/productCache.ts` y `API_Ingear/app/api/v1/endpoints/producto.py` |
| Oportunidades | `Front_Ingear/src/lib/oportunidadCache.ts` y `API_Ingear/app/api/v1/endpoints/oportunidad.py` |
| Paginación y sincronización incremental | [Guía de rendimiento F14](API_Ingear/docs/performance_f14.md) |
| Web y red local | [Publicación automática](docs/Publicacion_automatica.md) y [guía de Google Cloud](Guia_despliegue_google_cloud_IngeAr.md) |

## Consultas y cambios

- Responde en español. Si se pide una explicación, consulta el código o la
  documentación pertinente y señala la ruta donde se confirma la respuesta.
- Empieza desde la pantalla, el mensaje de error o el endpoint. Usa `rg` o
  `git ls-files` en carpetas concretas. Excluye dependencias, compilaciones,
  respaldos y temporales en búsquedas amplias.
- Para rendimiento, identifica primero si la demora está en la caché, la red o
  PostgreSQL. Reutiliza datos locales vigentes y agrupa lecturas repetidas,
  respetando el usuario, los permisos y la actualización de datos.
- Al cambiar el cálculo de cotizaciones, revisa la vista previa, el guardado
  en la API y el funcionamiento sin conexión. La API calcula los montos
  oficiales al guardar.

## Verificación y despliegue

- Ejecuta las comprobaciones del área modificada. El frontend usa
  `npm.cmd run test:unit` y `npm.cmd run typecheck`. Para la API, usa su
  `.venv` y los comandos del [README](API_Ingear/README.md) con una base de
  pruebas. Si se acordó agrupar cambios, valida al cierre del lote.
- La compilación LAN usa `npm.cmd run build:lan`. La web se publica por
  GitHub Actions desde `produccion` del repositorio raíz. Cuando se autorice la
  publicación, sigue la guía y confirma el resultado del flujo y de
  `/health/ready` desde Firebase Hosting.
- Conserva los cambios locales del usuario. Deja los secretos, archivos
  `.env`, respaldos y artefactos generados fuera de los commits.
