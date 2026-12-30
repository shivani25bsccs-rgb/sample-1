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
