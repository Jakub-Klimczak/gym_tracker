# Lab 4 report

## Done

- Gallery photo selection is wrapped in a service and invoked only after a tap.
- English and Polish strings come from ARB files.
- CI checks format, analysis and tests on pushes and pull requests.
- A web release build is the intended release artifact for this two-person section.

## Verification

On 2026-12-01, formatting and analysis passed, all 28 tests passed, and `flutter build web --release` completed. [Current GitHub CI runs](https://github.com/Jakub-Klimczak/gym_tracker/actions/workflows/ci.yml) show the branch status. The archive is prepared locally; GitHub Release must follow the reviewed merge.

## Screenshots

These are widget test previews. The error screenshot uses a fake photo service that throws when the gallery button is tapped.

![Gallery button](../screenshots/meal_form.png)

![Photo picker failure with manual fallback](../screenshots/photo_denied.png)

![Polish screen](../screenshots/login_pl.png)

## Problems and scope changes

- Browser gallery selection uses the browser file picker. A cancelled or failed picker leaves manual meal entry available.
- AI calorie estimation and watch sync were cut from the project card.

## Team

Jakub Klimczak and Kamil Howon built the application together.

[PR #4 (Kamil)](https://github.com/Jakub-Klimczak/gym_tracker/pull/4) supplied the navigation draft. [PR #5 (Jakub)](https://github.com/Jakub-Klimczak/gym_tracker/pull/5) contains the scoped completion. Both await review and merge.

## Evidence to add after release

- A real-device gallery selection screenshot from the live demo.
- Link to the web artifact and GitHub Release `v1.0.0`.
- Review links for both members after approval.
