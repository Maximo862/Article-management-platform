# Article Management

Aplicación full stack de gestión de artículos desarrollada originalmente en siete días como parte de una prueba técnica (Bindin.GG). Incluye autenticación, gestión privada de artículos y una página pública de autores y publicaciones.

El backend se desplegó inicialmente en Railway y despues se migró a un VPS Linux con Docker. Como extensión del proyecto, implementé y probé una arquitectura en AWS con Terraform, un pipeline de CI/CD y monitorización con CloudWatch

## Demo

[Ver aplicación](https://articles.maximokugler.com.ar/)

## Funcionalidades

- Registro, inicio y cierre de sesión con persistencia de la sesión
- Protección de rutas privadas y redirección al login cuando no hay una sesión válida
- Creación de artículos con título, contenido y URL de portada opcional
- Listado paginado de los artículos del usuario autenticado
- Detalle con autor, fecha de creación y última actualización
- Edición y eliminación únicamente por el propietario del artículo
- Confirmación mediante modal antes de eliminar un artículo
- Página pública con todos los autores registrados, incluidos los que todavía no publicaron, y cantidad de artículos por autor
- Búsqueda server-side por título, contenido o nombre del autor, con paginación
- Estados de carga, error y listas vacías, y diseño adaptable a desktop y mobile

## Stack tecnológico

### Frontend

- React 19 y TypeScript
- Vite 8
- HeroUI y Tailwind CSS 4
- TanStack Router, Query y Form
- Zod
- Cliente de Better Auth para React.

### Backend

- Node.js y typescript.
- Hono con `@hono/node-server`.
- MongoDB mediante el driver nativo
- Better Auth con adaptador de MongoDB
- Zod

### Infraestructura y DevOps

- Docker para contenerizar el backend
- Docker Hub como registro de imágenes
- VPS Linux para alojar el backend
- GitHub Actions para CI/CD
- Terraform y AWS (VPC, ECS Fargate, ECR, ALB, ACM, IAM, Secrets Manager, S3, CloudWatch y SNS)
- Vercel para el frontend
- MongoDB Atlas como base de datos administrada
- Railway como plataforma utilizada en el despliegue inicial

## Arquitectura

El repositorio es un monorepo administrado con npm workspaces:

```text
.
|-- client/                 # Aplicación React
|   `-- src/
|       |-- features/       # API, query keys y componentes de artículos ( preparado para escalar )
|       |-- lib/            # Cliente de autenticación
|       `-- routes/         # Rutas file-based de TanStack Router
|-- server/                 # API HTTP
|   `-- src/
|       |-- articles/       # Servicio y repositorio de artículos
|       |-- auth/           # Configuración de Better Auth
|       |-- config/         # Lectura y validación básica del entorno
|       |-- db/             # Conexión reutilizable a MongoDB
|       |-- middlewares/    # Sesión y requisito de autenticación
|       `-- routes/         # Endpoints de salud, artículos y página pública
|-- shared/                 # Esquemas Zod y tipos compartidos
|-- terraform/              # Infraestructura AWS como código
|-- .github/workflows/      # Integración y despliegue continuos
|-- .env.example
`-- package.json
```

- `client` contiene la interfaz, las rutas, los formularios y el acceso HTTP a la API
- `server` contiene la autenticación, reglas de negocio, acceso a MongoDB y endpoints HTTP
- `shared` evita duplicar contratos: exporta esquemas Zod y tipos usados por frontend y backend

## Decisiones técnicas

### Hono

La API se organiza en rutas y middlewares pequeños. Un middleware carga la sesión de Better Auth y otro exige autenticación en TODA la rama `/api/articles`

### MongoDB native driver

El backend usa el driver oficial directamente. La conexión se crea al iniciar el servidor y se reutiliza. La paginación se ejecuta en MongoDB mediante `skip` y `limit`; la página pública usa agrupación para contar artículos por autor y consultas con expresiones regulares escapadas para buscar por título, contenido o autor

### Better Auth

Better Auth maneja usuarios, sesiones y almacenamiento en Mongo. El frontend usa `createAuthClient` para registro, login, logout y consulta de sesión. Las solicitudes trabajan con cookies y `credentials: "include"`; el servidor limita CORS y los orígenes confiables mediante variables de entorno

### TanStack Router

Las rutas se generan a partir de archivos. `_authenticated` es un layout sin segmento visible que ejecuta `beforeLoad` y protege sus rutas hijas. Los parámetros, como `$articleId`, se obtienen de forma tipada desde la ruta

### TanStack Query

El estado remoto se organiza con query keys jerárquicas para listados privados, detalles, autores públicos y búsquedas paginadas. Después de crear o editar se guarda el detalle recibido con `setQueryData` y se invalidan los listados afectados (marcarlos desactualizados). Al cerrar sesión, limpio la caché privada para evitar que queden datos expuestos entre diferentes usuarios

### TanStack Form y Zod

TanStack Form administra estado, envío y errores de los formularios. Los esquemas Zod compartidos validan artículos en frontend y API; los formularios de autenticación también usan Zod antes de llamar a Better Auth. Los botones se deshabilitan durante el envío para evitar solicitudes duplicadas.

### Ownership de artículos

El autor se obtiene siempre de la sesión y nunca del cuerpo enviado por el cliente. Para editar o eliminar, el repositorio filtra simultáneamente por `_id` y `authorId`. La interfaz oculta acciones no permitidas, pero la autorización efectiva se valida en el servidor

## Despliegue e infraestructura

La aplicación utiliza una arquitectura separada entre frontend, backend y base de datos.

- **Frontend:** desplegado en Vercel.
- **Backend:** API de Hono ejecutándose dentro de un contenedor Docker en un VPS Linux.
- **Base de datos:** MongoDB Atlas.
- **Registro de imágenes:** Docker Hub.

### Migración de Railway a VPS

El backend se desplegó inicialmente en Railway. Posteriormente lo migré a un VPS Linux para centralizar la infraestructura y reducir la dependencia de servicios administrados.

Para realizar la migración:

1. Preparé un Dockerfile para construir y ejecutar el backend dentro de un contenedor.
2. Adapté la configuración del monorepo para incluir las dependencias y contratos compartidos necesarios.
3. Construí la imagen Docker y la publiqué en Docker Hub.
4. Descargué la imagen en el VPS y configuré las variables de entorno.
5. Inicié el contenedor exponiendo el puerto de la API y verifiqué su funcionamiento.

El frontend continúa alojado en Vercel y se comunica con el backend desplegado en el VPS.

### Despliegue en el VPS

El despliegue del backend se realiza manualmente utilizando Docker
cuando se necesita publicar una nueva versión:

1. Se construye una nueva imagen del backend
2. Se publica en Docker Hub
3. Se descarga la imagen actualizada en el VPS
4. Se recrea el contenedor con la configuración correspondiente
5. Se verifica el funcionamiento de la API

Esto me permitió trabajar con contenedores, registros de imágenes, administración de servidores Linux y migración de aplicaciones entre proveedores.

## Infraestructura AWS

Implementé una alternativa de despliegue del backend en AWS (región `us-east-2`) con una arquitectura distribuida en dos Availability Zones. Este entorno es experimental y reproducible: no necesita mantenerse activo para que funcione la demo pública.

### Diagrama de arquitectura

![Arquitectura AWS, CI/CD y monitorización](docs/ArticlesArchitecture.svg)

### Networking y ejecución del backend

- VPC con dos subredes públicas y dos privadas, distribuidas en dos Availability Zones.
- Application Load Balancer público con listener HTTPS y certificado de ACM validado por DNS.
- Target Group de tipo IP para las tareas de ECS, con health checks del backend.
- ECS Fargate en subredes privadas, sin IP pública, con dos tareas deseadas y 0,25 vCPU / 512 MiB de memoria por tarea.
- Un NAT Gateway con Elastic IP por zona para salida a Internet, incluyendo acceso a MongoDB Atlas y servicios de AWS.
- Security Groups que restringen el ingreso al backend al tráfico procedente del ALB por TCP 3000.
- ECR como registro de imágenes Docker del backend.

La separación entre subredes públicas y privadas evita exponer directamente los contenedores a Internet. La distribución Multi-AZ reduce la dependencia de una sola zona de disponibilidad; no implica por sí sola que todas las dependencias externas sean altamente disponibles.

### Infrastructure as Code

La configuración está en [terraform/](terraform/) y se divide en módulos:

- `network`: VPC, subredes, rutas, Internet Gateway y NAT Gateways.
- `alb`: balanceador, listeners, target group y su seguridad.
- `ecs`: repositorio ECR, clúster, servicio, task definition, roles de ejecución y seguridad.
- `monitoring`: alarmas, dashboard y notificaciones SNS.

El módulo raíz conecta los módulos mediante variables y outputs y configura ACM y la integración de GitHub Actions con IAM.

El estado remoto se almacena en un bucket S3 creado previamente, con versionado y locking mediante `use_lockfile = true`. El código Terraform y el archivo de bloqueo de providers se versionan en Git; el state, los planes y los archivos locales con valores sensibles no.

El servicio ECS utiliza `ignore_changes = [task_definition]` para que Terraform no revierta las revisiones desplegadas por el pipeline. Los cambios de configuración de la task definition requieren coordinar un nuevo despliegue.

### Seguridad

- GitHub Actions se autentica mediante OIDC y asume un rol IAM con credenciales temporales, sin guardar Access Keys permanentes en GitHub.
- La política de confianza del rol restringe el acceso al repositorio y a la rama autorizada.
- El execution role de ECS permite descargar imágenes de ECR, publicar logs y recuperar los secretos necesarios.
- MongoDB URI y Better Auth Secret se almacenan en Secrets Manager y se inyectan en el contenedor como variables de entorno.
- TLS termina en el ALB mediante ACM; el ALB se comunica con el backend por HTTP dentro de la VPC.

Para un entorno permanente, limitaría también la lista de acceso de MongoDB Atlas a los orígenes autorizados, incluyendo las IP de salida de los NAT Gateways.

### Monitorización y alertas

CloudWatch recibe los logs del backend mediante el driver `awslogs`, con retención de siete días. El dashboard centraliza métricas de ECS y del ALB:

| Métrica | Qué permite observar |
| --- | --- |
| CPUUtilization | Utilización de CPU del servicio |
| MemoryUtilization | Utilización de memoria RAM |
| RequestCount | Tráfico HTTP |
| HTTPCode_Target_5XX_Count | Errores 5XX del backend |
| HTTPCode_ELB_5XX_Count | Errores 5XX del balanceador |
| TargetResponseTime (p95) | Latencia de respuesta del target |
| HealthyHostCount / UnHealthyHostCount | Salud de los targets |

Se configuraron cuatro alarmas: CPU elevada, memoria elevada, targets no saludables y errores 5XX del backend. Las alarmas publican notificaciones en un topic SNS con suscripción por correo.

Verifiqué el dashboard con métricas reales y la recepción de una alerta por correo mediante una transición de estado simulada en CloudWatch. La simulación valida el envío de notificaciones, no una saturación efectiva de CPU. No se implementó tracing distribuido.

### Reproducir el entorno AWS

Requisitos adicionales:

- Terraform y AWS CLI configurados con acceso a una cuenta AWS.
- Bucket S3 para el remote state, según `terraform/backend.tf`.
- Secretos de MongoDB y Better Auth creados en Secrets Manager. Con las referencias ARN actuales, cada secreto debe contener su valor como texto plano, sin envoltorio JSON; Secrets Manager lo cifra en reposo.
- Acceso al DNS del dominio para validar el certificado ACM.
- Variables del entorno en un archivo local `terraform/dev.tfvars`, según `terraform/variables.tf`.

Desde la raíz del repositorio:

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

En una creación desde cero, validar el certificado mediante el registro CNAME de ACM antes de completar el despliegue del ALB. Si ECR todavía está vacío, crear inicialmente el servicio con `desired_count = 0`, publicar la imagen con el workflow de despliegue y luego cambiar el valor a 2 y aplicar de nuevo.

Configurar la variable de repositorio `AWS_DEPLOY_ROLE_ARN` con el output `github_deploy_role_arn` de Terraform. Confirmar la suscripción SNS por correo y verificar las tareas, health checks y métricas. Si se prueba el dominio contra AWS, evitar cambiar el DNS de la demo pública sin planificar el cambio.

Para eliminar el entorno experimental:

```bash
terraform destroy -var-file="dev.tfvars"
terraform state list
```

Revisar el plan de destrucción antes de confirmarlo. Los recursos creados fuera de este state, como el bucket S3 y los secretos manuales, requieren una revisión separada. También se deben revisar los costos de AWS y evitar lanzar el workflow de despliegue cuando el entorno no existe.

## Requisitos previos

- Node.js `^20.19.0` o `>=22.12.0`.
- npm.
- Una instancia accesible de MongoDB, local o en MongoDB Atlas.

## Instalación

1. Clonar o descargar el repositorio desde la URL de entrega y entrar en el directorio local:

```bash
cd Article-management-platform
```

2. Instalar las dependencias de todos los workspaces:

```bash
npm install
```

3. Crear el archivo de entorno en la raíz:

```bash
# macOS / Linux
cp .env.example .env

# Windows PowerShell
Copy-Item .env.example .env
```

4. Completar `.env` con la conexión de MongoDB y los valores del entorno local. Para generar un secreto aleatorio para Better Auth se puede usar:

```bash
node -e "console.log(require('node:crypto').randomBytes(32).toString('base64'))"
```

## Variables de entorno

El cliente y el servidor leen el mismo archivo `.env` ubicado en la raíz.

| Variable | Descripción | Valor local esperado |
| --- | --- | --- |
| `PORT` | Puerto HTTP del backend. | `3000` |
| `MONGODB_URI` | URI de conexión a MongoDB. Debe contener credenciales válidas cuando correspondan. | URI local o de Atlas |
| `MONGODB_DB_NAME` | Nombre de la base de datos utilizada por la aplicación y Better Auth. | `wortise_dev` |
| `BETTER_AUTH_SECRET` | Secreto aleatorio usado por Better Auth. No debe publicarse ni reutilizarse entre entornos. | Cadena aleatoria segura |
| `BETTER_AUTH_URL` | URL base pública del backend donde está montado Better Auth. | `http://localhost:3000` |
| `CLIENT_ORIGIN` | Origen exacto permitido por CORS y considerado confiable por Better Auth. | `http://localhost:5173` |
| `VITE_API_URL` | URL base que utiliza el frontend para llamar a la API. | `http://localhost:3000` |

El archivo `.env.example` documenta las variables necesarias. El archivo `.env` no debe versionarse.

## Ejecución local

Desde la raíz, levantar el backend:

```bash
npm run dev:server
```

En otra terminal, levantar el frontend:

```bash
npm run dev:client
```

- Frontend: `http://localhost:5173`
- Backend: `http://localhost:3000`
- Health check: `http://localhost:3000/health`

Comandos adicionales disponibles:

```bash
# Build y typecheck del frontend
npm run build -w client

# Typecheck del backend
npm run typecheck -w server

# Typecheck de los contratos compartidos
npm run typecheck -w shared

# Tests de integración del backend
npm run test -w server

# Verificar escritura y lectura en MongoDB
npm run verify:db -w server
```

`verify:db` crea un documento temporal en la colección `_phase2_check`, lo lee y luego lo elimina.

## Cómo probar la aplicación

1. Abrir `/` y comprobar la lista de autores y la búsqueda pública
2. Registrar un usuario con nombre, email y una contraseña de al menos 8 caracteres
3. Entrar en `My articles` y crear un artículo, con o sin portada
4. Revisar su detalle, editarlo y comprobar que las fechas y listados se actualicen sin recargar manualmente
5. Eliminarlo desde el modal de confirmación y verificar que desaparezca de los resultados privados y públicos
6. Crear una segunda cuenta e intentar acceder manualmente a la edición de un artículo de la primera: la interfaz debe mostrar acceso denegado y la API debe impedir la operación
7. Cerrar sesión y confirmar que `/articles` redirija a `/login`
8. Probar la interfaz en viewport mobile y desktop

## Consideraciones de seguridad

- Las credenciales y secretos se mantienen fuera del repositorio mediante `.env`
- Producción debe usar un `BETTER_AUTH_SECRET` fuerte, HTTPS y orígenes configurados con sus URLs reales
- Las cookies de sesión se envían con credenciales y CORS acepta únicamente `CLIENT_ORIGIN`.
- Las rutas de artículos requieren una sesión válida
- El ownership de edición y eliminación se verifica en MongoDB usando el usuario autenticado.
- La validación del frontend mejora la experiencia, pero la API vuelve a validar los datos de artículos con Zod

## Verificación

El código fue revisado, ejecutado y testeado manualmente durante el desarrollo. También se verificaron el build del frontend y el typecheck de frontend, backend y contratos compartidos.

El backend incluye tests de integración para autenticación, autorización, validación, búsqueda, paginación y el flujo CRUD principal. La suite utiliza Vitest, las solicitudes internas de Hono y una instancia temporal de MongoDB, aislada de las bases de desarrollo y producción

## Integración continua y despliegue

El workflow reutilizable `ci.yml` se ejecuta en pull requests y también es invocado por el workflow de despliegue AWS. Utiliza Node.js 26, instala dependencias con `npm ci` y verifica:

- typecheck de `shared` y `server`;
- build y typecheck de `client`;
- tests de integración del backend.

Las pruebas utilizan una instancia temporal de MongoDB, sin depender de la base de datos de producción.

El workflow `deploy-aws.yml` ejecuta el CI antes de publicar una imagen y desplegar el backend en AWS:

1. Autenticación en AWS mediante OIDC y un rol IAM.
2. Login en ECR, construcción de la imagen Docker y publicación con el SHA del commit y el tag `latest`.
3. Actualización de la imagen en la task definition de ECS.
4. Registro de una nueva revisión y actualización del servicio.
5. Espera hasta que el servicio se estabilice.

Se verificó una ejecución exitosa del pipeline con los nueve tests de integración aprobados y el despliegue del backend en ECS. El entorno AWS no está destinado a permanecer activo de forma continua; el despliegue solo debe ejecutarse cuando sus recursos existan. La demo en el VPS tiene un proceso de despliegue independiente.

## Uso de IA

Se utilizaron herramientas de IA como Claude y Codex como apoyo durante el desarrollo, principalmente para planificación, exploración de tecnologías nuevas, implementación asistida y parte de revisión de código. Las decisiones técnicas, integración, pruebas manuales y validación final fueron revisadas durante el desarrollo

## Posibles mejoras

Con más tiempo y crecimiento del proyecto, consideraría:

- Agregar un test E2E de navegador para el flujo principal
- Centralizar el mapeo de errores HTTP mediante un error handler global de Hono si aumenta la cantidad de rutas
- Agregar índices y una estrategia de búsqueda más escalable en MongoDB si aumenta significativamente el volumen de artículos
- Extraer hooks/componentes reutilizables cuando la lógica de queries y formularios empiece a repetirse entre páginas
- Incorporar una prueba HTTPS automatizada del entorno AWS y alertas de disponibilidad y latencia según el tráfico real
- Evaluar tracing distribuido y una estrategia de costos
