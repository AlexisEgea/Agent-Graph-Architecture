# Agent-Graph-Architecture

Clean starter base for **Agent-Graph-Architecture**. The repo is ready to build on: Python backend, static frontend, and WebSocket communication between them.

## Structure

```text
Agent-Graph-Architecture/
├── infra/
│   ├── env                       # Application username loaded with dotenv
│   ├── requirements.txt          # FastAPI, Uvicorn, websockets, python-dotenv, debugpy
│   └── docker/
│       ├── Dockerfile            # Python image for frontend and backend
│       ├── compose.yml           # Frontend image app:local, backend image app-backend:local
│       └── compose.debug.yml     # Debug override for frontend and backend
├── script/
│   ├── launch_program/           # Start frontend or backend, classic or debug
│   ├── remove_env/               # Delete the project Docker images
│   └── utils/                    # Docker Desktop loader for Git Bash
├── src/
│   ├── backend/                  # Application logic and event logging
│   ├── communication/            # FastAPI app, WebSocket manager, event queue
│   └── frontend/                 # HTML, CSS, and JavaScript UI
├── .vscode/launch.json           # Debug configs for Docker frontend and backend
└── README.md
```

- **Backend** (`src/backend`): runs the demo flow, stores events in a history, and pushes them to the queue.
- **Communication** (`src/communication`): serves the frontend, exposes `/ws`, and broadcasts queued events to connected clients.
- **Frontend** (`src/frontend`): opens a WebSocket and displays incoming event lines.

## Requirements

- Docker Desktop
- Git Bash, WSL, or another Bash shell for the helper scripts

The helper scripts start Docker Desktop automatically when the engine is not running.

## Run

The launch commands pass `infra/env` to Docker with `--env-file`.

___

### Frontend

```bash
bash script/launch_program/launch_project_docker_frontend.sh
```

or

```bash
docker compose --env-file infra/env -f infra/docker/compose.yml up --build frontend
```

The frontend is published on [http://127.0.0.1:8080](http://127.0.0.1:8080). After the page connects, the app loads `username` from `infra/env` with dotenv, logs `hello world user` three times, and the UI shows each line.

___

### Backend

```bash
bash script/launch_program/launch_project_docker_backend.sh
```

or

```bash
docker compose --env-file infra/env -f infra/docker/compose.yml up --build backend
```

## Debug

___

### Frontend

```bash
bash script/launch_program/launch_project_docker_frontend_debug.sh
```

or

```bash
docker compose --env-file infra/env -f infra/docker/compose.yml -f infra/docker/compose.debug.yml up --build frontend
```

The frontend waits for the debugger on port `5678`. In VS Code/Cursor, start **Python: Debug Docker Frontend**.

___

### Backend

```bash
bash script/launch_program/launch_project_docker_backend_debug.sh
```

or

```bash
docker compose --env-file infra/env -f infra/docker/compose.yml -f infra/docker/compose.debug.yml up --build backend
```

The backend waits for the debugger on port `5679`. In VS Code/Cursor, start **Python: Debug Docker Backend**.

## Remove the images

```bash
bash script/remove_env/remove_docker.sh
```

The script lists the project images first. If several images are found, choose `y` to remove all of them, `n` to cancel, or `select` to type the image names to remove, one per line.
