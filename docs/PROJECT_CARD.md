# gym_tracker

**Approval date:** 2026-10-20

## Description

gym_tracker helps you track your gym goals, bring personal activity data from
smartwatches into one place, and estimate calories from food photos with a
generative AI API.

## Features

- Track workouts, progress, and personal fitness goals.
- Add a workout manually with a validated form.
- Import activity data from compatible smartwatches.
- Estimate meal calories from images using AI.
- Review activity and nutrition insights in one place.

## UI

A simple, mobile-first dashboard for daily activity, workout progress, and
nutrition, with quick access to photo-based calorie estimates and goal tracking.

## Main screens

- Dashboard navigation
- Workout list
- Workout details
- Add workout form
- Fitness goals
- Nutrition and meal entries

## Scoped release

The final demo keeps the six screens above. Workouts use the included HTTP API, while the weekly target, personal goals and meals are stored locally. A meal photo can be selected from the device gallery; calories are entered manually. Watch import and AI calorie estimation were cut to keep the tested flow small and reliable. This scope change is recorded in the final report.
