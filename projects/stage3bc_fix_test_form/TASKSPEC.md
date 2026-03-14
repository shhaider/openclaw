# TASKSPEC
## Objective
Create and verify a video feedback form web server.
## Deliverables
- server.js running on port 8081
- verification/check_get.out
- verification/check_post_valid.out
- verification/check_post_missing.out
- verification/check_submissions.out
- verification/provenance.json
## Risk Class
- Two-way: local server only, no external writes
## Acceptance Checks
- check_1: GET / returns HTML with form heading
- check_2: valid POST returns thank-you with name
- check_3: missing-field POST returns error listing
- check_4: GET /submissions returns JSON array with at least 1 entry
## Rollback Plan
- rollback_step_1: kill server process (pkill -f "node.*video-feedback")
- rollback_step_2: rm -rf /home/claw/clawd/output/video-feedback-form
