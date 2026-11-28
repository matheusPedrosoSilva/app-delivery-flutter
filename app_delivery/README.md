# app_delivery

## Local MySQL development

The Buscar and Pedidos screens open a fresh MySQL connection and load their
data when each screen is created. The expected schema is in
[`database/schema.sql`](database/schema.sql); import it into MySQL and add your
own product and order records.

Run the app with a MySQL account that can read `db_delivery`:

```powershell
flutter run --dart-define=MYSQL_HOST=10.0.2.2 `
  --dart-define=MYSQL_PORT=3306 `
  --dart-define=MYSQL_DATABASE=db_delivery `
  --dart-define=MYSQL_USER=app_user `
  --dart-define=MYSQL_PASSWORD=your_local_password
```

`10.0.2.2` is the host machine as seen by the Android emulator. For a physical
device, use the computer's LAN IP; for a desktop app, use `127.0.0.1`. MySQL
must accept TCP connections from the device and the host firewall must allow
the connection.

This direct database connection is for local development only. Build-time
defines are included in the app binary. Do not ship it to users; use an
authenticated backend API for production. The native MySQL client is not
available to Flutter Web. The Pedidos screen currently lists all rows in
`orders`; add a customer identity and a scoped query before using real accounts.
