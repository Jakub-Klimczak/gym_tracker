# Final summary

## Planned and delivered

The project card proposed a gym dashboard, workout log, goals, nutrition, watch import and AI food photo estimates. The scoped release provides the six main screens, an HTTP workout log with server-side login and offline reading, local weekly and personal goals, and a local meal log with gallery photos. Three workout suggestions and sample API entries carry over from the earlier prototype. Watch import and AI estimates were cut so the core flow can be demonstrated and tested.

## Hardest problem

Keeping the workout list usable when the API fails: the repository saves the last successful response and returns it with an offline flag. The view model exposes that flag to the screen.

## Next time

Choose the backend and the smallest complete user flow before building detailed UI screens.

## Team contributions

Jakub Klimczak and Kamil Howon built the application together. The Git history currently uses the generic author `student`, so individual commits cannot reliably establish a finer division of work.
