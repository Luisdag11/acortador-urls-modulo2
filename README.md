# Módulo 1: Servicio de Acortamiento - Acortador de URLs

Este repositorio contiene el código fuente y la infraestructura como código (IaC) para el **Módulo 1: Servicio de Acortamiento**, componente inicial y crítico del proyecto integrador **Acortador de URLs con AWS + Terraform**.

##  Objetivo del Módulo
El objetivo principal de este servicio es procesar las peticiones de los usuarios para transformar una URL larga (ejemplo: `https://youtu.be/xFrGuyw1V8s?si=Biwdg-LYqohj05Px`) en un identificador alfanumérico único y corto, almacenando dicha relación en la base de datos para su posterior redirección.

### Características Clave:
* **Endpoint expuesto:** POST /shorten a través de Amazon API Gateway.
* **Lógica Serverless:** AWS Lambda escrita en Node.js que recibe la URL larga, genera un hash/código único y calcula los metadatos necesarios.
* **Persistencia Compartida:** Inserción y registro de los elementos en la tabla unificada de Amazon DynamoDB.
* **Habilitación de CORS:** Configuración nativa en las respuestas para permitir peticiones seguras desde el Frontend del Módulo 5.

## 🛠️ Tecnologías Utilizadas
* **AWS Lambda:** Cómputo sin servidor para ejecutar el algoritmo de acortamiento.
* **Amazon API Gateway:** Exposición del endpoint HTTP seguro y enrutamiento del método POST.
* **Amazon DynamoDB:** Base de datos NoSQL compartida para persistir la estructura de los enlaces cortos.
* **Terraform:** Declaración de recursos como código (IaC) para asegurar un despliegue idéntico y automatizado.

##  Estructura del Proyecto

acortador-modulo1/
├── lambda/
│   └── index.js          # Código fuente de la función (Generación de código e inserción en DB)
├── terraform/
│   ├── main.tf           # Configuración de recursos (Lambda, IAM Roles, API Gateway Integrations)
│   ├── variables.tf      # Definición de variables globales del entorno
│   └── outputs.tf        # Despliegue de variables finales (Endpoint Base de la API)
├── .gitignore            # Exclusión de archivos de estado local de Terraform y binarios comprimidos
└── README.md             # Documentación formal del módulo

🚀 Instrucciones de Despliegue Local
Prerrequisitos
AWS CLI instalado y autenticado en la cuenta de AWS (aws configure).

Terraform instalado globalmente (versión v1.0.0 o superior).

Pasos para Desplegar:
Dirígete a la carpeta de infraestructura:

Bash
cd terraform
Inicializa los proveedores de AWS necesarios:

Bash
terraform init
Genera y revisa el plan de ejecución:

Bash
terraform plan
Aplica los cambios de manera definitiva en la nube:

Bash
terraform apply --auto-approve
Al finalizar la ejecución, Terraform imprimirá en los Outputs la URL base del API Gateway que el frontend deberá consumir para enviar las peticiones de acortamiento.

 Permisos y Políticas (IAM)
La función Lambda ejecuta bajo un rol de IAM diseñado bajo el esquema de privilegios mínimos. Cuenta con permisos explícitos de escritura (dynamodb:PutItem) dirigidos exclusivamente a la tabla compartida de DynamoDB del proyecto, así como los permisos estándar para la transmisión de logs hacia Amazon CloudWatch para monitoreo en tiempo real.

 Autoría
Desarrollador Responsable: Luis garavito Hernandez
