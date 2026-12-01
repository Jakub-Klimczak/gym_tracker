# Lab 3 report

## Done

- PR #4 supplied the `go_router` navigation baseline, including a path parameter and tabs.
- The app now reads workouts from the included HTTP API and authenticates against that server.
- A successful response is cached; a failed refresh shows saved workouts with an offline banner.
- Weekly target and meals use local storage.

## Pull requests

- [PR #4 — navigation draft, Kamil Howon](https://github.com/Jakub-Klimczak/gym_tracker/pull/4)
- [PR #5 — scoped app completion, Jakub Klimczak](https://github.com/Jakub-Klimczak/gym_tracker/pull/5)

Both still require the team's review before merging.

## Verification

On 2026-12-01, `flutter analyze` reported no issues and `flutter test` passed 28 tests (15 unit and 13 widget). The offline cache is tested at both repository and widget level. [Current GitHub CI runs](https://github.com/Jakub-Klimczak/gym_tracker/actions/workflows/ci.yml) show the branch status.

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

- Reviews and the test run on the merged commit.
