# Anatomy of Autonomy — Build Registry

Companion repo for the SunnyBot app at GDG Sunnyvale's Anatomy of Autonomy
expo (May 7, 2026).

After an attendee builds their robot in the app and claims their Google
Cloud credit, the app sends them here. They open this repo in Cloud Shell
and run `register.sh` — the script reads their anatomy choices, enables
the right APIs on the credit-funded project, and "registers" their robot
to the Mountain View fleet.

## Files

- `TUTORIAL.md` — guided walkthrough rendered in the Cloud Shell tutorial
  pane. Loaded automatically by the deep link from the app.
- `register.sh` — interactive script: prompts for anatomy choices, enables
  APIs, mints an Assembly ID.

## Cloud Shell deep link

```
https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=<this-repo-url>&cloudshell_tutorial=TUTORIAL.md
```

## Publish checklist

1. Push this repo to `github.com/gdg-sunnyvale/anatomy-of-autonomy-build`
   (or update `src/lib/build-registry.ts` in the app to point elsewhere).
2. Make it public — Cloud Shell needs to clone it without auth.
3. Verify the deep link from the app's `/me` page actually clones and
   opens the tutorial.
