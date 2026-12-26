#!/bin/bash
# PENN / General Brand — Phase 1 diagnostics (READ-ONLY)
# Run on the Mac Mini:  bash penn_diagnostics.sh > ~/penn_report.txt 2>&1
# Changes nothing. Does not print secret values (tokens/keys are masked).

hr(){ printf '\n========== %s ==========\n' "$1"; }
mask(){ sed -E 's/((token|key|secret|password|api_key|bot_token)[^:=]*[:=][[:space:]]*["'"'"']?)[^"'"'"'[:space:]]+/\1****MASKED****/Ig'; }

hr "SYSTEM"
sw_vers; uname -m; sysctl -n machdep.cpu.brand_string
echo "RAM: $(( $(sysctl -n hw.memsize) / 1073741824 )) GB"
uptime
hr "MEMORY PRESSURE"; memory_pressure | tail -3
hr "TOP CPU"; ps -Ao pid,pcpu,pmem,comm -r | head -12
hr "DISK"; df -h / /System/Volumes/Data 2>/dev/null

hr "OLLAMA"
which ollama && ollama --version
ollama list
ollama ps
if ollama list | awk '{print $1}' | grep -qx 'penn9b:64k'; then
  ollama show penn9b:64k
  echo "--- test prompt ---"
  time ollama run penn9b:64k "Reply with exactly: PENN LOCAL OK"
else
  echo "penn9b:64k NOT FOUND — see list above"
fi
echo "--- API reachability ---"
curl -s -m 5 http://127.0.0.1:11434/api/version; echo
lsof -nP -iTCP:11434 -sTCP:LISTEN

hr "HERMES"
which hermes && hermes --version 2>/dev/null
ls -la ~/.hermes 2>/dev/null
for f in ~/.hermes/config.yaml ~/.hermes/config.yml; do [ -f "$f" ] && { echo "--- $f"; mask < "$f"; }; done
[ -f ~/.hermes/.env ] && { echo "--- ~/.hermes/.env (variable NAMES only)"; cut -d= -f1 ~/.hermes/.env; }
hermes status 2>/dev/null; hermes doctor 2>/dev/null
echo "--- skills / agents / memory dirs"
ls ~/.hermes/skills ~/.hermes/agents ~/.hermes/memories ~/.hermes/profiles 2>/dev/null
grep -rIl -i -E 'penn|scout|sentinel|lens|clerk|forge|relay|atlas' ~/.hermes 2>/dev/null | head -50

hr "SCHEDULED JOBS"
hermes cron list 2>/dev/null
ls ~/.hermes/cron 2>/dev/null
crontab -l 2>/dev/null
ls -la ~/Library/LaunchAgents
launchctl list | grep -v com.apple

hr "TELEGRAM (config presence only)"
grep -rIn -i 'telegram' ~/.hermes 2>/dev/null | mask | head -30

hr "CLAUDE / CHATGPT TOOLS"
which claude && claude --version
which codex && codex --version
ls -d /Applications/Claude.app /Applications/ChatGPT.app 2>/dev/null

hr "OBSIDIAN / BACKUPS"
ls -d ~/Documents/*Obsidian* ~/Obsidian* ~/Library/Mobile\ Documents/iCloud~md~obsidian/Documents/* 2>/dev/null
tmutil latestbackup 2>/dev/null; tmutil destinationinfo 2>/dev/null
find ~ -maxdepth 3 -iname '*backup*' -not -path '*/Library/*' 2>/dev/null | head -20

hr "NETWORK / REMOTE ACCESS (for MacBook link)"
scutil --get ComputerName; scutil --get LocalHostName
ipconfig getifaddr en0; ipconfig getifaddr en1
systemsetup -getremotelogin 2>/dev/null || echo "(remote login check needs sudo)"
which tailscale && tailscale status

echo; echo "DONE — no changes made."
