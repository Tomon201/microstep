---
trigger: always_on
---

---
trigger: model_decision
description: "Apply when configuring Docker, Render, Google Cloud Run, or Cloud Scheduler."
---
# Deployment Rules
- Dev hosting: Render free tier (account for ~50s cold start on client).
- Prod MVP hosting: Google Cloud Run (Docker, `--max-instances=2`, `$PORT`, Artifact Registry cleanup policy, Cloud Scheduler for push reminders).
