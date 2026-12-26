import asyncio
from contextlib import asynccontextmanager
from pathlib import Path
import sys

from fastapi import FastAPI, WebSocket
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

SRC_DIR = Path(__file__).resolve().parents[1]
BACKEND_DIR = SRC_DIR / "backend"
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from backend.main import run_hello_world_demo
from communication.ws_management.event_queue import event_queue
from communication.ws_management.ws_manager import broadcast, connect, disconnect

FRONTEND_DIR = Path(__file__).resolve().parents[1] / "frontend"


async def event_worker() -> None:
    """Continuously forward queued events to connected WebSocket clients."""
    while True:
        event = await event_queue.get()
        await broadcast(event)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Start and stop the background broadcaster with the API lifecycle."""
    worker_task = asyncio.create_task(event_worker())
    try:
        yield
    finally:
        worker_task.cancel()
        try:
            await worker_task
        except asyncio.CancelledError:
            pass


app = FastAPI(title="Agent-Graph-Architecture", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    """Keep a WebSocket connection open for live event streaming."""
    await connect(websocket)
    await asyncio.sleep(0.2)
    asyncio.create_task(run_hello_world_demo())
    try:
        while True:
            await websocket.receive_text()
    except Exception:
        disconnect(websocket)


app.mount("/", StaticFiles(directory=str(FRONTEND_DIR), html=True), name="frontend")
