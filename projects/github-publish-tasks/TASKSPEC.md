# GitHub Publish Tasks

## Objective
Push SoftSpot repository changes to GitHub (shhaider/softspot, public repo) using authenticated token.

## Context
- Repository: shhaider/softspot (public)
- Auth: GitHub token (already configured from earlier today's push)
- Config: Always sanitized (no secrets in repo)
- Blocked: Missing project directory and follow-up cron

## Tasks

### 1. Verify Repository State
- Check local softspot repo status
- Verify remote is shhaider/softspot
- Check for uncommitted changes

### 2. Push Changes
- Pull latest from origin
- Push any local changes
- Verify successful push

### 3. Update Tracking
- Log successful push in outbox
- Update commitments watchdog
- Create completion artifact

## Notes
- This is a one-time publish task
- No autonomous cycle needed
- Just verify and push
