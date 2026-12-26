#!/bin/bash

project_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
compose_file="$project_directory/infra/docker/compose.yml"
env_file="$project_directory/infra/env"
frontend_image="app:local"
backend_image="app-backend:local"

source "$project_directory/script/utils/docker_loader.sh"

image_is_listed() {
  local expected_image="$1"
  local listed_image
  for listed_image in "${@:2}"; do
    if [ "$listed_image" = "$expected_image" ]; then
      return 0
    fi
  done
  return 1
}

echo "-----------------------------------------------------------------------------"
echo "|                         Remove Image (docker)                             |"
echo "| Author : Alexis EGEA                                                      |"
echo "-----------------------------------------------------------------------------"
echo

echo "Project directory: $project_directory"
echo

echo "_____________________________________________________________________________"
echo "Checking Docker..."
if ! ensure_docker_running; then
  read -p "Press any key to close the terminal window..."
  exit 1
fi
echo

found_images=()
for image_name in "$frontend_image" "$backend_image"; do
  if docker image inspect "$image_name" >/dev/null 2>&1; then
    found_images+=("$image_name")
  fi
done

if [ "${#found_images[@]}" -eq 0 ]; then
  echo "No Docker image found with name: $frontend_image or $backend_image"
  read -p "Press any key to close the terminal window..."
  exit 0
fi

echo "Docker images to remove:"
for image_name in "${found_images[@]}"; do
  echo "$image_name"
done
echo

images_to_remove=()

if [ "${#found_images[@]}" -eq 1 ]; then
  read -p "Do you want to remove this Docker image? (y/N): " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Operation cancelled."
    read -p "Press any key to close the terminal window..."
    exit 0
  fi
  images_to_remove=("${found_images[@]}")
else
  echo "Choose an action:"
  echo "y      Remove all listed images"
  echo "n      Cancel"
  echo "select Remove only some images"
  echo
  read -p "Action (y/n/select): " confirm

  if [[ "$confirm" == "n" || "$confirm" == "N" || -z "$confirm" ]]; then
    echo "Operation cancelled."
    read -p "Press any key to close the terminal window..."
    exit 0
  fi

  if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
    images_to_remove=("${found_images[@]}")
  elif [[ "$confirm" == "select" || "$confirm" == "SELECT" ]]; then
    echo
    echo "Write the image names to remove, one per line."
    echo "Press Enter on an empty line to confirm."
    echo
    while true; do
      read -r selected_image
      if [ -z "$selected_image" ]; then
        break
      fi
      if ! image_is_listed "$selected_image" "${found_images[@]}"; then
        echo "Unknown image: $selected_image"
        continue
      fi
      if image_is_listed "$selected_image" "${images_to_remove[@]}"; then
        echo "Image already selected: $selected_image"
        continue
      fi
      images_to_remove+=("$selected_image")
      echo "Selected: $selected_image"
    done

    if [ "${#images_to_remove[@]}" -eq 0 ]; then
      echo "No image selected. Operation cancelled."
      read -p "Press any key to close the terminal window..."
      exit 0
    fi
  else
    echo "Invalid action: $confirm"
    read -p "Press any key to close the terminal window..."
    exit 1
  fi
fi

echo
echo "Images that will be removed:"
for image_name in "${images_to_remove[@]}"; do
  echo "$image_name"
done
echo

cd "$project_directory" || {
  echo "Failed to enter project directory: $project_directory"
  read -p "Press any key to close the terminal window..."
  exit 1
}

if [ -f "$env_file" ]; then
  docker compose --env-file "$env_file" -f "$compose_file" down --remove-orphans >/dev/null 2>&1 || true
else
  docker compose -f "$compose_file" down --remove-orphans >/dev/null 2>&1 || true
fi

failed=false
for image_name in "${images_to_remove[@]}"; do
  if ! docker image rm "$image_name"; then
    echo "Failed to remove Docker image: $image_name"
    failed=true
  fi
done

for image_name in "${images_to_remove[@]}"; do
  if docker image inspect "$image_name" >/dev/null 2>&1; then
    echo "Docker image still present: $image_name"
    failed=true
  fi
done

if [ "$failed" = true ]; then
  read -p "Press any key to close the terminal window..."
  exit 1
fi

echo "Docker images removed successfully."
echo
read -p "Press any key to close the terminal window..."
