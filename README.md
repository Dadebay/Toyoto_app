# CarCare project archive

This `car-care` branch preserves the `car_care` workspace. The Flutter app is in [`toyota_app/`](toyota_app/); the source images, videos, and car logo dataset are in [`car items/`](car%20items/). The working PDFs and related files are in [`tmp/`](tmp/).

The ZIP archive and `.glb` vehicle models are stored with Git LFS. Install Git LFS before cloning, or run `git lfs pull` afterward to download the actual files instead of pointer files.

```sh
git lfs install
git clone --branch car-care --single-branch https://github.com/Dadebay/Toyoto_app.git car_care
cd car_care
git lfs pull
cd toyota_app
flutter pub get
```

After downloading, run `shasum -a 256 -c ARCHIVE_SHA256.txt` from the archive root to verify the ZIP and 3D models.

Generated caches and local editor/session files (`.DS_Store`, `.claude`, `.idea`, `Pods`, `build`, `node_modules`, and `.dart_tool`) are excluded. The app source and project media are included.
