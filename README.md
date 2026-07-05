# FinTracker — Laboratorio Rails heredado

Este repositorio corresponde a una aplicación Rails deliberadamente heredada, diseñada como línea base para un laboratorio de actualización. Cada dependencia está fijada a versiones compatibles con el contexto técnico que se quiere emular, de modo que las regresiones durante la actualización puedan detectarse mediante la suite de pruebas.

## Stack tecnológico

| Componente     | Versión   |
| -------------- | --------- |
| Ruby           | 2.7.8     |
| Rails          | 6.0.0     |
| Bundler        | 2.4.22    |
| Sidekiq        | 5.2.9     |
| Redis (server) | 3.2       |
| Redis (gem)    | ~> 3.3.5  |
| SQLite3        | ~> 1.4    |
| Minitest       | ~> 5.10   |

## Estado de esta rama

Esta rama corresponde al tramo de actualización hacia Rails 6.0. La aplicación fue actualizada desde Rails 5.2.8.1, incorporando cambios de Ruby, Bundler, configuración de Rails, archivos de inicio, modelos y administración de recursos estáticos.

## Qué hace

FinTracker registra transacciones financieras, como depósitos y retiros, asociadas a cuentas. Cuando se crea una transacción, un worker de Sidekiq (`BalanceRecalculationWorker`) recalcula el saldo de la cuenta de forma asíncrona.

## Inicio rápido (Docker Compose)

```bash
# 1. Construir las imágenes
docker compose build

# 2. Configurar la base de datos de desarrollo
# Crea la base de datos, carga el esquema y agrega datos de muestra
docker compose run --rm web bundle exec rake db:setup

# 3. Iniciar todos los servicios (servidor web + worker de Sidekiq + servidor Redis)
docker compose up
```

* La aplicación está disponible en http://localhost:3000.
* La interfaz web de Sidekiq está en http://localhost:3000/sidekiq.

## Cómo verificar el trabajo en segundo plano de Sidekiq

1. Ingresa a http://localhost:3000/accounts/1.
2. Completa el formulario **New Transaction** (por ejemplo, Depósito $100) y haz clic en **Create Transaction**.
3. La página se recargará y mostrará la nueva transacción, pero el **Account Balance** podría no cambiar inmediatamente si Sidekiq todavía la está procesando.
4. Actualiza después de un segundo: ¡verás el saldo actualizado de forma asíncrona!
5. Revisa http://localhost:3000/sidekiq para ver las estadísticas de la tarea procesada.

## Ejecutar pruebas

```bash
# Configurar la base de datos de pruebas (primera vez)
docker compose run --rm -e RAILS_ENV=test web bundle exec rake db:setup

# Ejecutar la suite completa de pruebas
docker compose run --rm web bundle exec rails db:migrate
docker compose run --rm web bundle exec rails test
```

## Estructura del proyecto

```
app/
├── models/
│   ├── account.rb          # Cuenta con recálculo de saldo
│   └── transaction.rb      # Transacción con enum kind + callback after_create
├── workers/
│   └── balance_recalculation_worker.rb  # Worker de Sidekiq
├── controllers/
│   ├── accounts_controller.rb
│   └── transactions_controller.rb # Controlador interactivo de transacciones
└── views/
    └── accounts/
app/assets/
└── config/
    └── manifest.js # Configuración de recursos estáticos

test/
├── test_helper.rb          # Sidekiq::Testing.fake! + minitest-reporters
├── models/
|   ├── application_record.rb # Base común para los modelos
│   ├── account_test.rb     # 7 pruebas
│   └── transaction_test.rb # 9 pruebas
└── workers/
    └── balance_recalculation_worker_test.rb  # 4 pruebas
```

## Advertencias de actualización y compatibilidad con versiones antiguas

Durante la contenerización y configuración de este proyecto Rails 4.2.7.1, se encontraron varios problemas comunes al trabajar con aplicaciones heredadas. Estos ya están manejados en la base de código, pero sirven como aprendizajes para el laboratorio de actualización:

1. **Debian Stretch alcanzó el fin de soporte:**
   La imagen base `ruby:2.3.8-slim` usa Debian Stretch, cuyos repositorios oficiales de apt están descontinuados. En el `Dockerfile`, se ajustó la configuración de apt para usar `archive.debian.org` e ignorar las advertencias de expiración de GPG para que los paquetes de `apt-get` se instalen de manera confiable.
2. **Problemas con dependencias requeridas por otras gemas:**
   Sin restricciones explícitas, Bundler intenta instalar versiones modernas de `loofah` y `rails-html-sanitizer`, pero estas dependen de funcionalidades o clases disponibles solo en versiones más nuevas de `nokogiri`. Por ello, se fijaron versiones compatibles de `nokogiri`, `loofah` y `rails-html-sanitizer` en el `Gemfile`.
3. **`after_commit` en transacciones de prueba:**
   Debido a que las suites de prueba de Rails 4.2 envuelven las pruebas en transacciones de base de datos y les hacen rollback, los callbacks `after_commit` no se ejecutan. Se implementó `after_create` para asegurar que las tareas de Sidekiq se encolen correctamente durante las pruebas.
4. **Sintaxis obsoleta en Docker Compose:**
   La clave `version` fue eliminada para evitar advertencias con Docker Compose moderno.
5. **Actualización de Ruby y Bundler:**
   Rails 6 requiere una versión más reciente de Ruby, por lo que fue necesario actualizar la imagen base de Docker, la versión de Ruby y la versión de Bundler utilizada por el proyecto.
6. **Ajustes en archivos de inicio:**
   La actualización requirió modificar archivos de inicio de la aplicación para mantener compatibilidad con Rails 6 y sus dependencias.
7. **Base común para los modelos:**
   Se incorporó una base común para los modelos de la aplicación, siguiendo la convención usada por versiones modernas de Rails.
8. **Recursos estáticos:**
   Fue necesario agregar el archivo de configuración requerido para administrar los recursos estáticos de la aplicación en Rails 6.
9. **Gemas necesarias para Rails 6:**
   Se actualizaron o incorporaron gemas requeridas por Rails 6, revisando su compatibilidad con el resto del proyecto.

## Ramas de actualización

Las actualizaciones se realizaron en ramas separadas para aislar los cambios de cada tramo y facilitar la comparación entre versiones.

| Rama | Propósito |
| ---- | --------- |
| `main` | Línea base inicial con Ruby 2.3.8 y Rails 4.2.7.1. |
| `upgrade-4_2_11_3` | Actualización dentro de la serie Rails 4.2. |
| `upgrade-5_0_7_2` | Actualización hacia Rails 5.0.7.2. |
| `upgrade-5_1_7` | Actualización hacia Rails 5.1.7. |
| `upgrade-5_2_8_1` | Actualización hacia Rails 5.2.8.1. |
| `upgrade-6_0` | Actualización hacia Rails 6.0. |