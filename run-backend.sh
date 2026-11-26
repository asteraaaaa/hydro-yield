#!/bin/bash
# HydroYield backend: creates backend/venv on first run, then starts FastAPI.
# Run from the repository root:  ./run-backend.sh
set -e
cd "$(dirname "$0")"

if [ ! -d "backend/venv" ]; then
    echo "Creating Python virtual environment in backend/venv ..."
    python3 -m venv backend/venv 2>/dev/null || python -m venv backend/venv
fi

# Activate (bin/ on macOS/Linux, Scripts/ on Windows Git Bash)
if [ -f backend/venv/bin/activate ]; then
    source backend/venv/bin/activate
else
    source backend/venv/Scripts/activate
fi

pip install -q -r backend/requirements.txt

echo "Backend: http://localhost:8000   API docs: http://localhost:8000/docs"
# The app imports the "backend" package, so it must be started from the repo root
uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000
