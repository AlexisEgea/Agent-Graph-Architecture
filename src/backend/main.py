import asyncio
import os
import sys
from pathlib import Path

from dotenv import dotenv_values, load_dotenv

BACKEND_DIR = Path(__file__).resolve().parent
SRC_DIR = BACKEND_DIR.parent
PROJECT_DIR = SRC_DIR.parent
ENV_FILE = PROJECT_DIR / "infra" / "env"

if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))
if str(SRC_DIR) not in sys.path:
    sys.path.insert(0, str(SRC_DIR))

from utils.dataclass.history import History
from utils.log_event import log_event

load_dotenv(ENV_FILE)


def get_username() -> str:
    """Return the username loaded from the project env file."""
    username = dotenv_values(ENV_FILE).get("username")
    if username:
        return username
    return os.getenv("username", "")


async def run_hello_world_demo() -> History:
    """Log hello world three times, waiting one second between each event."""
    history = History.create()
    username = get_username()
    await asyncio.sleep(5)
    for _ in range(3):
        log_event(history, "process", f"hello world {username}")
        await asyncio.sleep(1)
    return history


async def main() -> None:
    """Run the local hello-world demo."""
    await run_hello_world_demo()


if __name__ == "__main__":
    asyncio.run(main())
