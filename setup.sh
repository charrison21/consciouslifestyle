#!/usr/bin/env bash
# Setup script for Paperclip AI on this environment.
# Run once before starting the server for the first time.

set -e

# 1. Generate the en_US.UTF-8 locale (required by embedded-postgres initdb)
locale-gen en_US.UTF-8

# 2. Install paperclipai globally (or use npx) and expose the embedded-postgres
#    binaries to the postgres system user that postgres runs under.
NPX_CACHE=$(find /root/.npm/_npx -name "initdb" 2>/dev/null | head -1 | xargs -I{} dirname {} | xargs -I{} dirname {} | xargs -I{} dirname {})
if [ -n "$NPX_CACHE" ]; then
  chmod o+x /root /root/.npm /root/.npm/_npx
  HASH_DIR=$(ls /root/.npm/_npx/ | head -1)
  chmod o+x "/root/.npm/_npx/$HASH_DIR"
  chmod -R o+rX "$NPX_CACHE/@embedded-postgres/"
fi

# 3. Pre-create the database directory owned by the postgres user so that
#    embedded-postgres can initialise it without permission errors.
DB_DIR="$HOME/.paperclip/instances/default/db"
if [ ! -d "$DB_DIR" ]; then
  mkdir -p "$DB_DIR"
  chown postgres:postgres "$DB_DIR"
fi

echo "Setup complete. Run: npx paperclipai run"
