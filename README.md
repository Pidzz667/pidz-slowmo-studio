# PIDZ SLOWMO STUDIO

Flutter Android project. You can build the APK from an Android phone using GitHub Actions; Android Studio is not required.

## Build APK using only your phone
1. Sign in to GitHub in Chrome and create a new empty repository, for example `pidz-slowmo-studio`.
2. Extract this ZIP using your phone's file manager.
3. Upload the extracted project files and folders to the repository. Make sure `.github/workflows/android.yml` is included. GitHub's web uploader may hide dot-folders; if it does, create `.github/workflows/android.yml` directly in GitHub using the same file contents.
4. Open the repository's **Actions** tab. If asked, enable workflows.
5. Open **Build PIDZ SLOWMO STUDIO APK**, then choose **Run workflow**. A push to `main` also starts a build.
6. Wait until the run finishes with a green check. Open the run, scroll to **Artifacts**, and download `pidz-slowmo-studio-apk`.
7. Extract the downloaded artifact ZIP. Install `app-release.apk` on your phone. Allow installation from that browser/file manager when Android asks.

## Build locally
Requires Flutter SDK, Android SDK command-line tools, and JDK 17:
```bash
flutter create . --platforms=android --org com.pidz
flutter pub get
flutter build apk --release
```

## Current features
- Import a video and preview it.
- Speed control from 0.10x to 1.00x.
- Export MP4 H.264.
- FFmpeg `minterpolate` motion-compensated frame interpolation.
- Output frame-rate choices: 30, 60, 90, 120 FPS.
- Optional slowed audio.
- Save output to gallery.
- Offline processing; no cloud processing and no watermark.

## Quality notes
`minterpolate` is motion-estimation interpolation, not an AI RIFE model. It can create artifacts around fast motion, occlusions, and motion blur. High FPS and long videos are demanding on phone hardware.

## Licensing
This project currently depends on `ffmpeg_kit_flutter_new`. Check the package's supported platforms, distribution terms, and FFmpeg licensing before public distribution.
