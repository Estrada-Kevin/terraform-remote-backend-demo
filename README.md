## Terraform Remote Backend - Demo
Este proyecto implementa una arquitectura de backend remoto en Terraform siguiendo prácticas utilizadas en entornos productivos.
- AWS S3 para almacenamiento del state remoto
- AWS DynamoDB para locking (control de concurrencia)
- Separación de entornos (dev/prod)
- Estructura modular reutilizable

El objetivo es simular una arquitectura real utilizada en equipos DevOps

## Arquitectura
Terraform CLI -> Amazon S3 (Remote State Storage) -> Amazon DynamoDB (State Locking) 

## Decisiones de diseño
- Se utiliza Amazon S3 como backend remoto para evitar el uso de state local
- Se implementa DynamoDB como mecanismo de locking para prevenir race conditions
- El backend se externaliza mediante archivos backend.hcl para evitar hardcodear configuración sensible
- Los entornos se separan mediante keys distintas dentro del mismo bucket
- Versioning y server-side encryption están habilitados para proteger el state

## Configuración de variables
Por razones de seguridad, los archivos terraform.tfvars no se incluyen en el repositorio (incluidos en .gitignore) para evitar exponer configuraciones sensible en el repositorio.

Cada entorno incluye un archivo terraform.tfvars.example que sirve como plantilla

Antes de ejecutar plan o apply, se debe crear el archivo real a partir del ejemplo

Luego ajustar los valores según sea necesario

# Cada entorno utiliza:
- Una key distinta en S3(dev/app/... y prod/app/...)
- La misma tabla de locking (hecho a propósito para simplificar el laboratorio)
- Configuración independiente mediante variables

## Estructura del proyecto
modules/
app/

environments/
dev/
backend.hcl
main.tf
terraform.tfvars.example

prod/
backend.hcl
main.tf
terraform.tfvars.example

## Backend Remoto
La configuración del backend no está hardcodeada en el código principal. 

Se utiliza un archivo externo 'backend.hcl' por entorno:

bucket = "nombre-del-bucket"
key = "dev/app/terraform.tfstate"
region = "us-east-1"
dynamodb_table = "nombre-tabla-lock"
encrypt = true

Esto permite:
- No exponer detalles sensibles en el código
- Separar configuración de infraestructura
- Facilitar uso en distintos entornos

## Inicialización del Entorno
Desde la carpeta del entorno (por ejemplo environments/dev):

terraform init -reconfigure -backend-config="backend.hcl"

# Plan 
terraform plan -var-file="terraform.tfvars"

# Apply 
terraform apply -var-file="terraform.tfvars"

## Locking (Control de Concurrencia)
El locking se implementa mediante DynamoDB

Cuando Terraform ejecuta plan o apply:
- Intenta crear un registro en la tabla DynamoDB
- Si el lock ya existe, la operación falla
- Se evita que múltiples usuarios modifiquen el state simultáneamente

Ejemplo de error esperado:

'Error acquiring the state lock'

Esto protege contra race conditions y corrupción del state

## Buenas Prácticas implementadas
- State remoto en S3
- Versioning habilitado en el bucket
- Server-side encryption activada
- Locking mediante DynamoDB
- Separación de entornos mediante keys distintas
- Backend externalizado con backend.hcl
- .gitignore

## Notas
Este proyecto está diseñado con fines educativos y de portfolio.
No se crean recursos de infraestructura productivos (como EC2, VPC, RDS, etc.)

La finalidad es demostrar:
- Comprensión del manejo de state en Terraform
- Implementación de locking real
- Estructuración profesional de repositorio