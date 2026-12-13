#!/usr/bin/env bash
# ==============================================================================
#  CRONTUI UNIT TESTS
# ==============================================================================

# Source the main crontui file (it won't run the main loop because of the guard)
source ./crontui

# Test status counter
failed=0
passed=0

assert_equals() {
    local expected="$1"
    local actual="$2"
    local msg="$3"
    
    if [ "$expected" = "$actual" ]; then
        echo -e "\033[0;32m✔ PASS:\033[0m $msg"
        ((passed++))
    else
        echo -e "\033[0;31m✘ FAIL:\033[0m $msg"
        echo "   Expected: '$expected'"
        echo "   Actual:   '$actual'"
        ((failed++))
    fi
}

echo "Running CronTUI Unit Tests..."
echo "============================================================"

# 1. Test dow_to_name
assert_equals "Mon" "$(dow_to_name 1)" "dow_to_name 1 -> Mon"
assert_equals "Sun" "$(dow_to_name 7)" "dow_to_name 7 -> Sun"
assert_equals "Sun" "$(dow_to_name 0)" "dow_to_name 0 -> Sun"
assert_equals "Sat" "$(dow_to_name 6)" "dow_to_name 6 -> Sat"

# 2. Test in_list
in_list 3 "1 2 3 4"
assert_equals "0" "$?" "in_list 3 in '1 2 3 4' -> true (0)"
in_list 5 "1 2 3 4"
assert_equals "1" "$?" "in_list 5 in '1 2 3 4' -> false (1)"

# 3. Test expand_field
assert_equals "0 6 12 18" "$(expand_field "*/6" 23 | xargs)" "expand_field */6 max 23"
assert_equals "1 2 3 4 5" "$(expand_field "1-5" 7 | xargs)" "expand_field 1-5 max 7"
assert_equals "1 3 5" "$(expand_field "1,3,5" 7 | xargs)" "expand_field 1,3,5 max 7"
assert_equals "0 1 2 3" "$(expand_field "*" 3 | xargs)" "expand_field * max 3"

# 4. Test get_job_label
assert_equals "multicloud-sync" "$(get_job_label "/usr/local/bin/cron-notify.sh --success multicloud-sync -- bash -c '...'")" "get_job_label with --success flag"
assert_equals "cron-digest (Lab)" "$(get_job_label "CRON_DIGEST_LABEL=Lab /usr/local/bin/cron-digest.sh")" "get_job_label with CRON_DIGEST_LABEL"
assert_equals "backup.sh" "$(get_job_label "/root/scripts/backup.sh --all")" "get_job_label fallback to basename"

# 5. Test is_cronjob
is_cronjob "0 */6 * * * /usr/local/bin/cron-notify.sh"
assert_equals "0" "$?" "is_cronjob on active job -> true (0)"

is_cronjob "# 0 */6 * * * /usr/local/bin/cron-notify.sh"
assert_equals "0" "$?" "is_cronjob on disabled job -> true (0)"

is_cronjob "# disabled 2026-05-20: migratie voltooid"
assert_equals "1" "$?" "is_cronjob on plain comment -> false (1)"

is_cronjob "@daily /root/scripts/backup.sh"
assert_equals "0" "$?" "is_cronjob on special @daily syntax -> true (0)"

is_cronjob "# @reboot /root/scripts/backup.sh"
assert_equals "0" "$?" "is_cronjob on disabled @reboot syntax -> true (0)"

is_cronjob ""
assert_equals "1" "$?" "is_cronjob on empty string -> false (1)"

# 6. Test next_run_epoch (fixed "now": Sun 2026-12-13 22:00 UTC)
NOW=1797199200
assert_equals "1797217200" "$(TZ=UTC next_run_epoch 0 3 '*' '*' '*' $NOW)" "next_run daily 03:00 -> tomorrow 03:00"
assert_equals "1797199260" "$(TZ=UTC next_run_epoch '*' '*' '*' '*' '*' $NOW)" "next_run every minute -> next minute"
assert_equals "1797222600" "$(TZ=UTC next_run_epoch 30 4 '*' '*' 1 $NOW)" "next_run Mon 04:30 -> tomorrow"
assert_equals "1797206400" "$(TZ=UTC next_run_epoch 0 0 1 '*' 1 $NOW)" "next_run DOM/DOW OR -> Monday before the 1st"
assert_equals "1835395200" "$(TZ=UTC next_run_epoch 0 0 29 2 '*' $NOW)" "next_run Feb 29 -> leap year 2028"
assert_equals "1797200100" "$(TZ=UTC next_run_epoch '*/15' '*' '*' '*' '*' $NOW)" "next_run step */15 -> 22:15"
assert_equals "1797201000" "$(TZ=UTC next_run_epoch '0,30' '*' '*' '*' '*' $NOW)" "next_run list 0,30 -> 22:30"
assert_equals "1798761600" "$(TZ=UTC next_run_epoch 0 0 1 1 '*' $NOW)" "next_run yearly Jan 1 -> 2027"

# 7. Test alias_to_fields
assert_equals "0 0 * * *" "$(alias_to_fields @daily)" "alias @daily -> 0 0 * * *"
assert_equals "0 * * * *" "$(alias_to_fields @hourly)" "alias @hourly -> 0 * * * *"
assert_equals "" "$(alias_to_fields @reboot)" "alias @reboot -> no schedule"

# 8. Test describe_schedule
assert_equals "elke dag om 03:00" "$(describe_schedule 0 3 '*' '*' '*')" "describe daily 03:00"
assert_equals "elke maandag om 04:30" "$(describe_schedule 30 4 '*' '*' 1)" "describe Monday 04:30"
assert_equals "elke 15 minuten" "$(describe_schedule '*/15' '*' '*' '*' '*')" "describe every 15 minutes"
assert_equals "elke minuut" "$(describe_schedule '*' '*' '*' '*' '*')" "describe every minute"
assert_equals "elk uur op :15" "$(describe_schedule 15 '*' '*' '*' '*')" "describe hourly at :15"
assert_equals "op dag 1 van de maand om 00:00" "$(describe_schedule 0 0 1 '*' '*')" "describe monthly on day 1"
assert_equals "elke werkdag om 09:00" "$(describe_schedule 0 9 '*' '*' '1-5')" "describe weekdays 09:00"
assert_equals "elk weekend om 10:00" "$(describe_schedule 0 10 '*' '*' '0,6')" "describe weekend 10:00"
assert_equals "elke 30 minuten tussen 01:00 en 06:59" "$(describe_schedule '*/30' '1-6' '*' '*' '*')" "describe step in hour range"
assert_equals "elk uur tussen 09:00 en 17:00" "$(describe_schedule 0 '9-17' '*' '*' '*')" "describe hourly in hour range"
assert_equals "elke minuut tussen 22:00 en 23:59" "$(describe_schedule '*' '22-23' '*' '*' '*')" "describe every minute in hour range"
assert_equals "elke dag om 08:00, 12:00, 18:00" "$(describe_schedule 0 '8,12,18' '*' '*' '*')" "describe hour list"

# 9. Test get_job_label script extraction
assert_equals "backup.sh" "$(get_job_label "bash -c '/root/scripts/backup.sh --all'")" "get_job_label bash -c script"
assert_equals "disk-guard.sh" "$(get_job_label "sleep 30 && /usr/local/bin/disk-guard.sh")" "get_job_label sleep && script"
assert_equals "sync.py" "$(get_job_label "python3 /opt/tools/sync.py --fast")" "get_job_label python3 script"
assert_equals "healthcheck.sh" "$(get_job_label "FOO=bar /usr/local/bin/healthcheck.sh")" "get_job_label env assignment"
assert_equals "remux.sh" "$(get_job_label "flock -n /tmp/job.lock /root/scripts/remux.sh")" "get_job_label flock script"

# 10. Test crontab_backup (stubbed crontab, temp backup dir)
TEST_TMP=$(mktemp -d)
BACKUP_DIR="$TEST_TMP/backups"
crontab() {
    if [ "$1" = "-l" ]; then
        echo "0 3 * * * /root/scripts/backup.sh"
        echo "*/5 * * * * /usr/local/bin/healthcheck.sh"
    fi
}
BACKUP_FILE=$(crontab_backup)
assert_equals "0" "$?" "crontab_backup succeeds"
assert_equals "2" "$(grep -c . "$BACKUP_FILE")" "crontab_backup saves both jobs"
# Pruning: create 12 fake older backups, then one more real backup
for i in $(seq -w 1 12); do echo "x" > "$BACKUP_DIR/crontab-20260101-0000$i.txt"; done
crontab_backup >/dev/null
assert_equals "10" "$(ls "$BACKUP_DIR"/crontab-*.txt | wc -l | tr -d ' ')" "crontab_backup prunes to newest 10"
unset -f crontab

# 11. Test load_digest_status / failed_mark
DIGEST_FILE="$TEST_TMP/runs.tsv"
printf '2026-12-13 03:00\tbackup\tOK\t12s\t\n' > "$DIGEST_FILE"
printf '2026-12-13 04:00\tbackup\tFAILED\t3s\texit 1\n' >> "$DIGEST_FILE"
printf '2026-12-13 04:05\thealthcheck\tSUCCESS\t1s\t\n' >> "$DIGEST_FILE"
load_digest_status
assert_equals "fail" "${DIGEST_STATUS[backup]}" "digest last status wins (backup failed)"
assert_equals "ok" "${DIGEST_STATUS[healthcheck]}" "digest healthcheck ok"
assert_equals "" "${DIGEST_STATUS[unknown]:-}" "digest unknown task has no status"
case "$(failed_mark backup)" in
    *"laatste run mislukt"*) assert_equals "mark" "mark" "failed_mark marks failed job" ;;
    *) assert_equals "mark" "no mark" "failed_mark marks failed job" ;;
esac
assert_equals "" "$(failed_mark healthcheck)" "failed_mark silent for ok job"
# Numeric exit codes, as stored by cron-notify (0 = ok, anything else = fail)
printf '2026-12-13 05:00\twacht\t0\t0s\t0\n' > "$DIGEST_FILE"
printf '2026-12-13 05:01\tjob\t1\t1s\t0\n' >> "$DIGEST_FILE"
load_digest_status
assert_equals "ok" "${DIGEST_STATUS[wacht]}" "digest exit code 0 -> ok"
assert_equals "fail" "${DIGEST_STATUS[job]}" "digest exit code 1 -> fail"
rm -rf "$TEST_TMP"

# 12. Test shift_time (planner)
assert_equals "30 3" "$(shift_time 0 3 30)" "shift 03:00 +30m -> 03:30"
assert_equals "45 2" "$(shift_time 0 3 -15)" "shift 03:00 -15m -> 02:45"
assert_equals "15 0" "$(shift_time 45 23 30)" "shift 23:45 +30m wraps to 00:15"
assert_equals "45 23" "$(shift_time 15 0 -30)" "shift 00:15 -30m wraps to 23:45"
assert_equals "" "$(shift_time '*/5' '*' 30)" "shift refuses non-fixed schedule"

# 13. Test job_script_path
assert_equals "/root/scripts/backup.sh" "$(job_script_path "bash -c '/root/scripts/backup.sh --all'")" "script path from bash -c"
assert_equals "/usr/local/bin/disk-guard.sh" "$(job_script_path "sleep 30 && /usr/local/bin/disk-guard.sh")" "script path after sleep"
assert_equals "" "$(job_script_path "echo hello")" "no script path in plain command"

echo "============================================================"
echo -e "Summary: \033[0;32m$passed passed\033[0m, \033[0;31m$failed failed\033[0m"

if [ $failed -eq 0 ]; then
    exit 0
else
    exit 1
fi
