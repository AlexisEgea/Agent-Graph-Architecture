#!/bin/bash

project_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
compose_file="$project_directory/infra/docker/compose.yml"
compose_debug_file="$project_directory/infra/docker/compose.debug.yml"
env_file="$project_directory/infra/env"

source "$project_directory/script/utils/docker_loader.sh"

echo "-----------------------------------------------------------------------------"
echo "|                 Launch Frontend Debug (docker)                            |"
echo "| Author : Alexis EGEA                                                      |"
echo "-----------------------------------------------------------------------------"
echo

echo "Project directory: $project_directory"
echo "Compose file: $compose_file"
echo "Compose debug file: $compose_debug_file"
echo "Env file: $env_file"
echo

if [ ! -f "$env_file" ]; then
  echo "Env file not found: $env_file"
  read -p "Press any key to close the terminal window..."
  exit 1
fi

echo "_____________________________________________________________________________"
echo "Checking Docker..."
if ! ensure_docker_running; then
  read -p "Press any key to close the terminal window..."
  exit 1
fi
echo

echo "_____________________________________________________________________________"
echo "Launching frontend in debug mode..."
echo "docker compose --env-file infra/env -f infra/docker/compose.yml -f infra/docker/compose.debug.yml up --build frontend"
echo
cd "$project_directory" || {
  echo "Failed to enter project directory: $project_directory"
  read -p "Press any key to close the terminal window..."
  exit 1
}

docker compose --env-file "$env_file" -f "$compose_file" -f "$compose_debug_file" up --build frontend
