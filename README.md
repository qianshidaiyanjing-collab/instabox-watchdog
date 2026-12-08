# instabox-watchdog

Every 5 minutes GitHub Actions checks an InstaBox machine and starts it again
if it was paused (for example at the free plan's 8-hour limit) or stopped.

- `watchdog.sh`: the check. Needs the repository secret `INSTABOX_API_KEY`.
- `heartbeat.yml`: a commit twice a month, so GitHub keeps the schedule on.
