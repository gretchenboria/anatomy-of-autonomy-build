# The Anatomy of Autonomy — First Synthesis

<walkthrough-author name="GDG Sunnyvale" repositoryUrl="https://github.com/gdg-sunnyvale/anatomy-of-autonomy-build"/>

You built a robot in the SunnyBot app. You claimed a Google Cloud credit.
Now you'll fuel its first synthesis: enable Vertex AI, make a real Gemini
call from your project, and mint your Certificate of Manufacturing.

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

## Run the synthesis

```bash
bash register.sh
```

The script will, in order:

1. **Enable** `aiplatform.googleapis.com` on your project (paid by your
   credit).
2. **Read your manifest** — credit code (from your locker), chassis,
   material, mind.
3. **Build with AI** — call Vertex Gemini from *your* project to mint a
   one-line **First Operations Directive** specific to your stack
   (referencing real control concepts — costmaps, impedance, BC, depth
   fusion — appropriate to the mind you picked).
4. **File the manifest** — POST to SunnyBot, which stamps your build,
   issues your **Certificate of Manufacturing**, and prints its URL.

## You're synthesized

Open the Certificate URL the script prints and send it to print
(`Cmd/Ctrl+P`) — the page is laid out as a print-ready Manufacturing
Certificate. Show your Assembly ID to a GDG organizer for your build
sticker.

<walkthrough-conclusion-trophy></walkthrough-conclusion-trophy>
