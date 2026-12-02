# HEARTBEAT.md

Run these scheduled checks on each heartbeat cycle. If everything is healthy and nothing requires Jamal's attention, reply strictly with `HEARTBEAT_OK` and do not send a WhatsApp notification.

## 1. Server Health Check
- Check disk usage (`df -h`) against thresholds in `USER.md` (>= 80% warn, >= 90% critical).
- Check memory usage (`free -m`) and 15-minute load average (`uptime`).
- Check for failed systemd units (`systemctl --failed --no-pager`).
- If a critical threshold is breached or a monitored service has failed, alert Jamal immediately with the failing unit/metric and a proposed remediation.

## 2. Inbox Triage Check
- Check unread emails via the `google-workspace` MCP server using the `inbox-triage` skill.
- Surface only **Urgent** or **VIP** items immediately.
- Hold routine **Action Needed** and **FYI** items for the next scheduled summary window.

## 3. Quiet Hours & Deduplication
- Respect Jamal's quiet hours in `USER.md` for non-critical items.
- Do not repeat an identical alert within 2 hours unless the severity escalates.
- Log every heartbeat check outcome to `/opt/jim-openclaw/logs/actions.jsonl`.

