# Lab 3 report

## Done

- PR #4 supplied the `go_router` navigation baseline, including a path parameter and tabs.
- The app now reads workouts from the included HTTP API and authenticates against that server.
- A successful response is cached; a failed refresh shows saved workouts with an offline banner.
- Weekly target and meals use local storage.

## Verification

On 2026-12-01, `flutter analyze` reported no issues and `flutter test` passed 25 tests (14 unit and 11 widget). The offline cache is tested at both repository and widget level.

## Screenshots

The following are widget test previews with a fake API.

![Login](../screenshots/login.png)

![Online workouts](../screenshots/workouts.png)

![Offline banner and cached workouts](../screenshots/offline.png)

## Problems and scope changes

- PR #4 covered navigation but not remote data, login or offline behavior; those were completed on top of it.
- The approved card included watch sync and AI calorie estimates. They are outside this small release.

## Team

Jakub Klimczak and Kamil Howon built the application together.

## Evidence to add after team review

- Reviewed PR links for both members.
- Link to the test run on the merged commit.
