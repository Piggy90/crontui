# Changelog

All notable changes to the `CronTUI` project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.2.4-dev] - 2026-12-13

### Added
- Work in progress for next release.

## [1.2.3] - 2026-12-13

### Added
- **Diff preview**: add, edit, remove, toggle and shift show a -/+ diff and ask for confirmation before writing the crontab.
- **Shift planner**: menu `s` moves a fixed-time job by N minutes, with the same diff and backup. Day fields stay as they are, including across midnight.
- **systemd timers**: menu `t` and `crontui --timers` list systemd timers next to the cronjobs.
- **Live mode**: `crontui --live` refreshes the per-job agenda every 30 seconds. The week timeline marks the current hour with ◆.
- **JSON export**: `crontui --json` prints every job with label, schedule, description, command, next run and last digest status.
- **Agenda filter**: `crontui --next --filter TERM` keeps only jobs whose label contains TERM.
- **Doctor checks**: `--doctor` warns about duplicate job lines and scripts that are missing or not executable.
- **Numeric digest status**: an exit code in the digest counts too. `0` is ok, any other number is a failed run.

## [1.2.2] - 2026-12-13

### Added
- **Human schedule text**: `describe_schedule` explains a schedule in Dutch ("elke maandag om 04:30", "elke 15 minuten"). Shown in the job list, the edit screen and the next-runs agenda.
- **Smarter job labels**: the label is the script path inside the command, so `bash -c '.../metrics.sh'`, `sleep 30 && ...`, `flock` and `python3 script.py` no longer show up as "bash" or "sleep".
- **Aliases in every view**: `@daily`, `@weekly` and the other aliases count in the week, day, month and year views and in conflict detection.
- **One line per job**: menu `n` and `crontui --next --per-job` list each job once, so every-minute jobs do not fill the agenda. `crontui --next` still lists repeated runs.
- **Crontab backup and undo**: every add, edit, remove and toggle stores a timestamped crontab in `~/.local/share/crontui/backups/` (override with `CRONTUI_BACKUP_DIR`). Only the newest 10 are kept. Menu `u` restores a backup and backs up the current crontab first, so an undo can be undone.
- **Failed-run marks**: when the digest file exists, the job list and the agenda show a red `✘ laatste run mislukt` after a job whose latest run failed. The match is the digest Task column against the job label.
- **Hour ranges and hour lists**: `*/30 1-6 * * *` reads as "elke 30 minuten tussen 01:00 en 06:59", `0 9-17 * * *` as "elk uur tussen 09:00 en 17:00", `* 22-23 * * *` as "elke minuut tussen 22:00 en 23:59", and `0 8,12,18 * * *` as "elke dag om 08:00, 12:00, 18:00".

## [1.2.1] - 2026-12-13

### Added
- **Next runs agenda**: menu option `n` and `crontui --next [N]` list the next upcoming runs across active jobs, in chronological order. `@reboot` jobs are listed separately. DOM and DOW both set means either one matches, same as the heatmaps.

## [1.2.0] - 2026-06-30

### Added
- **In-place Cron Editing**: Added interactive menu option `3` to edit existing cronjobs (schedule expression, command, and status) in-place without deleting and recreating.
- **Task Suspend and Resume**: Added interactive menu option `5` to toggle cronjob active state (`AAN`/`UIT`) by comment-prefixing (`# `) directly in the user's crontab while fully preserving formatting and surrounding comment blocks.

## [1.1.2] - 2026-06-23

### Added
- **Interactive Visual Styling**: Colorful outputs in conflict detection (Yellow for warnings, Cyan for jobs, Red for times, Dim for dividers) with built-in `NO_COLOR` environment variable support.
- **Command Path Toggle**: Interactive `v` key toggle in the conflict detector to switch dynamically between simplified command labels and full command paths.

## [1.1.1] - 2026-06-23

### Added
- **Command De-cluttering**: Cleans up and simplifies cronjob command paths and notification wrappers (such as `cron-notify.sh` or complex bash execution subshells) in the interactive conflict visualizer for improved readability.

## [1.1.0] - 2026-06-23

### Added
- **Cron Conflict Detection**: A new interactive menu option `c` that parses the crontab and flags scheduling conflicts where multiple cronjobs are scheduled at the exact same minute within the weekly cycle. It highlights the overlapping jobs and displays the list of conflict times (excluding high-frequency daemon-like jobs that run every minute to prevent visual noise).

## [1.0.0] - 2026-06-22

### Added
- **Visual Timelines**:
  - Horizontal **Week Timeline** mapping hourly schedule density.
  - Interactive **Day Zoom View** showing minute-resolution horizontal slots with consolidated job labels.
  - **Month Heatmap** visual calendar showing active scheduling density.
  - **Year Heatmap** rendering a 3x4 grid of all 12 months with day-by-day job density blocks (`■`).
- **Interactive TUI Core**:
  - Main menu interface using zero-delay single-key selections.
  - Safe interactive cron addition with validation and removal by index.
  - On-demand sandboxed execution/test-runs of active cronjobs.
  - Service health checking (daemon active state, active jobs count, and syslog inspection).
  - Configurable environment variable overrides for custom log and digest directories (`CRONTUI_LOG_DIR`, `CRONTUI_DIGEST_FILE`).
- **Doctor Diagnostics**: Command-line flag `--doctor` / `-d` to run environment health checks.
- **Documentation**: Professional English README.md with ASCII diagrams and installation guide.
