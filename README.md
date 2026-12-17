# AstraBar – Bar & Beverage POS and Stock App

A simple mobile point-of-sale and inventory app for bars. Staff register and log in, manage products and stock, record sales, and review analytics.

## Features

- Login, registration and password recovery.
- Product catalogue (add, view, update).
- Stock levels and stock transactions.
- Sales capture and sales history.
- Dashboard and analytics.

## Tech stack

- **Mobile:** Flutter (`lib/`)
- **Backend:** PHP REST API with MySQL (`BACKEND/`): auth, products, stock, sales, analytics

## Getting started

```bash
flutter pub get
flutter run
```

Backend: import `BACKEND/vsellar.sql` into MySQL, set your credentials in `BACKEND/config.php`, and set the API base URL in `lib/api_service.dart`.

## Release signing

Keystores and `key.properties` are not committed. Generate your own for release builds.
