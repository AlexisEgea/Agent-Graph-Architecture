#!/bin/bash

# Ensure Docker CLI is available and the engine is running.

to_unix_path() {
  local input_path="$1"
  if [ -z "$input_path" ]; then
    return 1
  fi

  if command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$input_path"
  else
    echo "$input_path"
  fi
}

docker_is_ready() {
  docker info >/dev/null 2>&1
}

find_docker_desktop() {
  local local_appdata
  local program_files
  local candidate

  local_appdata="$(to_unix_path "${LOCALAPPDATA:-}")"
  program_files="$(to_unix_path "${PROGRAMFILES:-}")"

  for candidate in \
    "$local_appdata/Programs/DockerDesktop/Docker Desktop.exe" \
    "$program_files/Docker/Docker/Docker Desktop.exe" \
    "/c/Program Files/Docker/Docker/Docker Desktop.exe" \
    "/mnt/c/Program Files/Docker/Docker/Docker Desktop.exe"
  do
    if [ -n "$candidate" ] && [ -f "$candidate" ]; then
      echo "$candidate"
      return 0
    fi
  done

  return 1
}

start_docker_desktop() {
  local docker_desktop_path

  docker_desktop_path="$(find_docker_desktop || true)"
  if [ -n "$docker_desktop_path" ]; then
    if command -v cygpath >/dev/null 2>&1; then
      cmd.exe //c start "" "$(cygpath -w "$docker_desktop_path")" >/dev/null
    else
      "$docker_desktop_path" >/dev/null 2>&1 &
    fi
    return 0
  fi

  if [[ "$OSTYPE" == "darwin"* ]]; then
    open -a Docker >/dev/null 2>&1
    return 0
  fi

  if command -v systemctl >/dev/null 2>&1; then
    systemctl start docker >/dev/null 2>&1 || sudo systemctl start docker >/dev/null 2>&1 || true
    return 0
  fi

  return 1
}

ensure_docker_running() {
  local timeout_seconds=180
  local elapsed=0

  if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed or not in PATH."
    echo "Install Docker Desktop: https://www.docker.com/products/docker-desktop/"
    return 1
  fi

  if docker_is_ready; then
    echo "Docker is running."
    return 0
  fi

  echo "Docker is not running. Starting Docker Desktop..."
  if ! start_docker_desktop; then
    echo "Could not start Docker Desktop automatically."
    echo "Please open Docker Desktop, then rerun this script."
    return 1
  fi

  while ! docker_is_ready; do
    if [ "$elapsed" -ge "$timeout_seconds" ]; then
      echo "Docker did not become ready within ${timeout_seconds} seconds."
      echo "Please wait until Docker Desktop is fully started, then rerun this script."
      return 1
    fi
    sleep 3
    elapsed=$((elapsed + 3))
    echo "Waiting for Docker... (${elapsed}s)"
  done

  echo "Docker is ready."
}
