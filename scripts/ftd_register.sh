#!/usr/bin/env bash
set -euo pipefail

# Registers an FTD with cdFMC by SSHing to the device (optionally through a
# bastion host) and pasting the generated registration command.
#
# Required environment variables:
#   FTD_IP            - IP address of the FTD
#   FTD_PASSWORD      - FTD admin password
#   FTD_COMMAND       - The generated_command from sccfm_ftd_device
#
# Optional environment variables (bastion):
#   BASTION_HOST      - Bastion/jump host address
#   BASTION_PORT      - Bastion SSH port (default: 22)
#   BASTION_USERNAME  - Bastion SSH username
#   BASTION_PASSWORD  - Bastion SSH password

: "${FTD_IP:?FTD_IP is required}"
: "${FTD_PASSWORD:?FTD_PASSWORD is required}"
: "${FTD_COMMAND:?FTD_COMMAND is required}"

FTD_USER="admin"

# Check for sshpass
if ! command -v sshpass &>/dev/null; then
  echo "ERROR: sshpass is required but not installed. Install it with: brew install hudochenkov/sshpass/sshpass" >&2
  exit 1
fi

SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"

if [[ -n "${BASTION_HOST:-}" ]]; then
  BASTION_PORT="${BASTION_PORT:-22}"
  : "${BASTION_USERNAME:?BASTION_USERNAME is required when BASTION_HOST is set}"
  : "${BASTION_PASSWORD:?BASTION_PASSWORD is required when BASTION_HOST is set}"

  echo "Connecting to FTD ${FTD_IP} via bastion ${BASTION_HOST}:${BASTION_PORT}..."

  # SSH through bastion to FTD and run the registration command
  sshpass -p "${BASTION_PASSWORD}" \
    ssh ${SSH_OPTS} \
      -p "${BASTION_PORT}" \
      "${BASTION_USERNAME}@${BASTION_HOST}" \
      "sshpass -p '${FTD_PASSWORD}' ssh ${SSH_OPTS} ${FTD_USER}@${FTD_IP} '${FTD_COMMAND}'"
else
  echo "Connecting directly to FTD ${FTD_IP}..."

  sshpass -p "${FTD_PASSWORD}" \
    ssh ${SSH_OPTS} \
      "${FTD_USER}@${FTD_IP}" \
      "${FTD_COMMAND}"
fi

echo "Registration command sent successfully."
