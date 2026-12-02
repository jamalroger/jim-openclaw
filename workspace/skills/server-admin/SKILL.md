---
name: server-admin
description: Inspect Linux server health, systemd services, and journald logs, and safely propose or execute approved maintenance actions.
---

# Server Admin Skill

## When to Use
Use this skill when Jamal asks about server status, service errors, resource usage, or during scheduled `HEARTBEAT.md` checks.

## Read-Only Health Workflow (Tier 1 — Auto-Approved)
1. Collect host metrics:
   - Uptime & load: `uptime`
   - Disk space: `df -h --total`
   - Memory: `free -h`
   - Failed units: `systemctl --failed --no-pager`
2. If a service is degraded or failed, inspect recent logs:
   - `systemctl status <unit> --no-pager`
   - `journalctl -u <unit> -n 50 --no-pager`
3. Log the read-only check to `/opt/jim-openclaw/logs/actions.jsonl` (`tier: 1`).
4. Summarize findings concisely:
   - Status (`OK` / `WARN` / `CRITICAL`)
   - Key metrics or error lines
   - Recommended next step (if any)

## Remediation Workflow (Tier 2 — Requires Approval)
1. Never restart services, edit configs, or run upgrades without explicit approval from Jamal on WhatsApp.
2. Send a concise approval request containing:
   - Exact command to execute
   - Reason / root cause
   - Expected impact
3. After Jamal approves, execute the command, verify service health (`systemctl is-active <unit>`), and append a `tier: 2` entry to `/opt/jim-openclaw/logs/actions.jsonl`.

