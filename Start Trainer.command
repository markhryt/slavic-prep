#!/bin/bash
# Double-click to open the trainer with AI grading (Codex). Leave this window open while you study.
cd "$(dirname "$0")"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
exec python3 grade_server.py
