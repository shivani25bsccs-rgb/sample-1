# FieldSales Beat preparation

This workspace contains two projects:

- `src/` is the existing React 18, TypeScript, Vite, Tailwind, Recharts, and Lucide EHS application.
- `Source-Code/` is the existing Flutter 3 application, currently branded as DogParksNear.

No existing source or configuration file was modified. The Flutter FieldSales Beat foundation is isolated under `Source-Code/lib/field_sales_beat/` and can be run without replacing the existing app:

```bash
cd Source-Code
flutter run -t lib/field_sales_beat_main.dart
```

Run tests with:

```bash
cd Source-Code
flutter test
```

The foundation includes beat route/customer/stop models, an in-memory repository, responsive Material 3 navigation, today-beat progress, visit cards, customer directory, and profile screens. The blue-and-white interface adapts from mobile bottom navigation to a desktop navigation rail.

FieldSales Beat also includes a local demo authentication flow with email/password validation, password visibility controls, registration, reset-request UI, salted SHA-256 password hashing, login throttling, and role-aware Sales Executive/Manager navigation. It is not a production identity system: accounts are in memory, password reset does not send email, and credentials need to move to a server-backed identity provider before release.

The interactive dashboard displays total retailers, today's visits, completed and pending visits, order volume, daily and monthly sales, and target achievement. It includes responsive KPI cards, selectable 7-day/30-day sales charts, tap-to-inspect bar values, and a monthly target progress chart.
