# The Anatomy of Autonomy — Final Synthesis

<walkthrough-author name="GDG Sunnyvale" repositoryUrl="https://github.com/gdg-sunnyvale/anatomy-of-autonomy-build"/>

You built a robot in the SunnyBot app. You claimed a Google Cloud credit.
Now you'll fuel its final synthesis: enable the APIs your stack needs and
mint a fleet Assembly ID.

## Redeem your credit

Open the credit redemption page and paste the code from your locker.

<walkthrough-pin-section-icon></walkthrough-pin-section-icon>
<walkthrough-open-link url="https://console.cloud.google.com/education">
Redeem credit
</walkthrough-open-link>

When the credit is on the active project, come back here.

## Confirm your project

```bash
gcloud config get-value project
```

If that's empty or wrong, set it to the project the credit was applied to:

```bash
gcloud config set project <YOUR_PROJECT_ID>
```

## Run the registration script

```bash
bash register.sh
```

The script will:

1. Enable `aiplatform.googleapis.com` and `translate.googleapis.com` (your
   credit pays).
2. Ask for your three primary anatomy choices (chassis, material, mind).
3. Print an Assembly ID like `aGl4ZG9ndA-MV-2026` — your robot's identity
   in the Mountain View fleet registry.

## You're synthesized

Show the Assembly ID to a GDG organizer to receive your build sticker.

<walkthrough-conclusion-trophy></walkthrough-conclusion-trophy>
