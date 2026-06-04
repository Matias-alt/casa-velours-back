# Casa Velours Back

Backend API-only en Ruby on Rails con PostgreSQL para el ecommerce Casa Velours.

## Requisitos

- Ruby compatible con el proyecto
- PostgreSQL corriendo localmente
- Bundler

## Instalación local

```bash
bundle install
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
bin/rails server
```

## Bases de datos

- Desarrollo: `casa_velours_back_development`
- Test: `casa_velours_back_test`
- Producción: `casa_velours_back_production`

## Datos iniciales

Los seeds crean categorías, productos base y un usuario administrador:

- Email: `admin@casavelours.cl`
- Password: `cambiar123`

## Nota

La estructura deja preparada la base para pagos con Webpay, pero no integra Webpay todavía. No hay JWT ni controllers de ecommerce en esta etapa.
