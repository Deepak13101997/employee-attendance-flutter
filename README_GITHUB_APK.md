

## Build a free Android APK with GitHub Actions

This project ZIP includes `.github/workflows/android-apk.yml`. The workflow generates the missing Android platform folder, builds a release APK, and uploads it as a downloadable workflow artifact.

1. Create a GitHub repository and upload/extract the contents of this project folder into the repository root (so `pubspec.yaml` is at the root).
2. Push the files to the `main` branch (or `master`).
3. Open the repository's **Actions** tab and select **Build Android APK**. If it does not start automatically, choose **Run workflow**.
4. Wait for the workflow to finish successfully.
5. Open the completed workflow run, scroll to **Artifacts**, and download `employee-attendance-release-apk`.
6. Extract the downloaded artifact ZIP; it contains `app-release.apk`.

GitHub Free includes a monthly Actions usage allowance for private repositories; public repositories use standard hosted runners at no charge within GitHub's applicable limits. Check GitHub's current usage limits for your account.
