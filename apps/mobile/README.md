# Flatirons Mobile

Flutter app for the Flatirons CSV Product Importer. Upload a CSV, track processing in real time, and browse imported products with search, sort, and pagination.

## Stack

- **State**: Riverpod (codegen) + Freezed v3
- **Navigation**: go_router
- **HTTP**: Dio
- **File picking**: file_picker

## Running the app

Make sure the API is running first (`apps/api` on port 3001).

```bash
flutter pub get
flutter run
```

The API base URL defaults to `http://localhost:3001/api`. To run on a **physical device**, update the base URL in `lib/core/api/api_client.dart` to your machine's local IP (e.g. `http://192.168.0.x:3001/api`).

## Code generation

After modifying any `@freezed` or `@riverpod` annotated class:

```bash
dart run build_runner build --delete-conflicting-outputs
# or watch mode:
dart run build_runner watch --delete-conflicting-outputs
```

## Testing with the CSV file

The sample `data.csv` lives at `apps/api/data.csv` in the repo root.

### iOS Simulator
Drag `data.csv` from Finder and drop it onto the simulator window — it will appear in the **Files** app. Then tap the upload area in the app and pick it from Files.

### iOS Physical Device
AirDrop `data.csv` to yourself → tap **Save to Files** → open the app and pick it.

### Android Emulator
```bash
adb push apps/api/data.csv /sdcard/Download/data.csv
```
Then pick it from the Downloads folder in the app.

### Android Physical Device
Connect via USB and copy `data.csv` to the device storage, or share it via any messaging app and save to Files.
