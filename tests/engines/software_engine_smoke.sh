#!/usr/bin/env bash
set -euo pipefail
slug="${1:-stage3d_sw_smoke_$(date +%Y%m%d_%H%M%S)}"
base="$(/home/claw/clawd/scripts/engines/init_software_project.sh "$slug")"

/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" intake "create and test a minimal video feedback form"
/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" plan

cat > "$base/verification/implement_cmd.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
cat > "/home/claw/clawd/projects/STAGE3D_SLUG/src/server.js" <<"JS"
const http = require("http");
const fs = require("fs");
const path = require("path");
const out = path.join(__dirname, "..", "outputs", "submissions.json");
if (!fs.existsSync(out)) fs.writeFileSync(out, "[]");
const server = http.createServer((req, res) => {
  if (req.method === "GET" && req.url === "/") {
    res.writeHead(200, {"content-type":"text/plain"});
    return res.end("video-feedback-form");
  }
  if (req.method === "POST" && req.url === "/submit") {
    let b = "";
    req.on("data", c => b += c);
    req.on("end", () => {
      const data = JSON.parse(fs.readFileSync(out, "utf8"));
      data.push({at:new Date().toISOString(), payload:b});
      fs.writeFileSync(out, JSON.stringify(data, null, 2));
      res.writeHead(201); res.end("ok");
    });
    return;
  }
  res.writeHead(404); res.end("not-found");
});
server.listen(18991, "127.0.0.1");
setTimeout(() => server.close(), 4000);
JS
cat > "/home/claw/clawd/projects/STAGE3D_SLUG/tests/verify.sh" <<"SH2"
#!/usr/bin/env bash
set -euo pipefail
node "/home/claw/clawd/projects/STAGE3D_SLUG/src/server.js" >/tmp/STAGE3D_SLUG_server.log 2>&1 &
PID=$!
sleep 1
curl -fsS http://127.0.0.1:18991/ >/tmp/STAGE3D_SLUG_get.out
curl -fsS -X POST http://127.0.0.1:18991/submit -d "feedback=great" >/tmp/STAGE3D_SLUG_post.out
sleep 1
kill "$PID" 2>/dev/null || true
grep -q "video-feedback-form" /tmp/STAGE3D_SLUG_get.out
grep -q "ok" /tmp/STAGE3D_SLUG_post.out
SH2
chmod +x "/home/claw/clawd/projects/STAGE3D_SLUG/tests/verify.sh"
SH
chmod +x "$base/verification/implement_cmd.sh"
sed -i "s/STAGE3D_SLUG/$slug/g" "$base/verification/implement_cmd.sh"

/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" implement --cmd "bash $base/verification/implement_cmd.sh"

/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" verify --cmd "cd /home/claw/clawd/projects/$slug/tests && ./verify.sh"
/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" review
/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" finalize

cat > "$base/outputs/RUNBOOK.md" <<RB
# Runbook
- Start: node src/server.js
- Verify: tests/verify.sh
- Outputs: outputs/submissions.json
RB

echo "$slug"
