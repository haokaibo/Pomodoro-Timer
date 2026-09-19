
# Pomodoro Timer: GitHub Actions Build, Release & Execution Guide

This document records the exact configuration steps to set up automated builds and releases via GitHub Actions for **Pomodoro Timer**, along with the procedure to run the release binary on macOS.

---

## 1. GitHub Actions Workflow Configuration

To build the macOS app and automatically publish the release asset, create or update `.github/workflows/release.yml` in your repository with the following configuration:

```yaml
name: Build and Release

on:
  push:
    tags:
      - 'v*'            # Triggers automatically on version tags (e.g., v1.0.0)
  workflow_dispatch:    # Allows manual runs from the GitHub Actions tab

jobs:
  build-and-release:
    runs-on: macos-latest
    permissions:
      contents: write   # Grants permission to create GitHub Releases

    steps:
      - name: Checkout Code
        uses: actions/checkout@v4

      - name: Select Xcode Version
        run: sudo xcode-select -s /Applications/Xcode.app

      - name: Build macOS Executable / App
        run: |
          xcodebuild -project "Pomodoro Timer.xcodeproj" \
                     -scheme "Pomodoro Timer" \
                     -configuration Release \
                     -sdk macosx \
                     -destination 'platform=macOS' \
                     -derivedDataPath build \
                     CODE_SIGN_IDENTITY="" \
                     CODE_SIGNING_REQUIRED=NO \
                     CODE_SIGNING_ALLOWED=NO \
                     clean build

      - name: Archive Binary
        run: |
          cd build/Build/Products/Release
          zip -r Pomodoro-Timer-macOS.zip "Pomodoro Timer.app"

      - name: Create GitHub Release
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: |
          gh release create ${{ github.ref_name }} build/Build/Products/Release/Pomodoro-Timer-macOS.zip \
            --title "Release ${{ github.ref_name }}" \
            --notes "Automated release build for ${{ github.ref_name }}"

```

---

## 2. Crucial Xcode Build Settings (Lessons Learned)

When building macOS applications via `xcodebuild` in headless CI runners, keep the following settings in mind:

1. **Target SDK & Destination:**
* `-sdk macosx` and `-destination 'platform=macOS'` must be explicitly set so `xcodebuild` does not select iOS Simulator destinations.


2. **Disabling Code Signing (No Apple Developer Certificate):**
* Flags `CODE_SIGN_IDENTITY=""`, `CODE_SIGNING_REQUIRED=NO`, and `CODE_SIGNING_ALLOWED=NO` prevent build failures caused by missing development keys on the runner.


3. **Artifact Path Alignment:**
* The archive step compresses `Pomodoro Timer.app` inside `build/Build/Products/Release/`.
* The release step targets `build/Build/Products/Release/Pomodoro-Timer-macOS.zip` directly to avoid working directory path mismatches.



---

## 3. Triggering a Release

To trigger a automated release build, tag your target commit and push the tag to GitHub:

```bash
# Create a new release tag
git tag v1.0.0

# Push tag to GitHub
git push origin v1.0.0

```

*Alternatively, click **Run workflow** on the [GitHub Actions page](https://github.com/haokaibo/Pomodoro-Timer/actions?utm_source=gemini).*

---

## 4. Running the Downloaded App on macOS

Because the app is compiled on GitHub Actions without an official Apple Developer ID certificate and notarization, macOS Gatekeeper attaches a quarantine attribute when downloading the `.zip` file, showing the error:

> *"Pomodoro Timer" is damaged and can’t be opened. You should move it to the Trash.*

### How to Execute the Unsigned App Locally

1. Unzip `Pomodoro-Timer-macOS.zip` and move `Pomodoro Timer.app` to your `/Applications` directory (or any local folder).
2. Open **Terminal** and remove the quarantine flag:

```bash
xattr -cr "/Applications/Pomodoro Timer.app"

```

3. Launch **Pomodoro Timer.app** normally from Finder or Launchpad.
