# CampusFlow

CampusFlow is a Flutter lift monitoring dashboard prototype for the six lifts in CHRIST University’s Central Block.

## Dashboard pages

- **Overview:** lift count, moving lifts, total people waiting, and a quick status preview.
- **Lifts:** current floor, Up/Down/Idle direction, and update time for each lift.
- **Queues:** floor selector with separate Up and Down waiting counts and a total.

The current version uses clearly marked sample data. The refresh button advances the preview values. It does not access a camera, connect to physical lift sensors, use Supabase, or include authentication yet.

## Run the app

From the project folder:

```bash
flutter pub get
flutter run
```

Choose an Android emulator or connected device when Flutter asks for a target. Use the bottom navigation bar to switch between Overview, Lifts, and Queues.

## Next integration step

When the dashboard UI is ready, connect its lift and floor queue models to Supabase Realtime. Keep sample preview data visibly separate from real sensor readings so users can tell which values are live.
