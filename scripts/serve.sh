#!/bin/bash
# serve executable - start HTTP server

# Default to port 8000
port="${1:-8000}"
echo "Starting server on http://localhost:$port"
python3 -m http.server "$port"
