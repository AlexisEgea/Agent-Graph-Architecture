import os
import uvicorn

def run_server() -> None:
    """Resolve host/port settings and start the FastAPI server."""
    host = os.getenv("COMMUNICATION_HOST", "127.0.0.1")
    port = int(os.getenv("COMMUNICATION_PORT", "8080"))

    public_host = os.getenv("COMMUNICATION_PUBLIC_HOST")
    public_port = os.getenv("COMMUNICATION_PUBLIC_PORT")
    public_url = f"http://{public_host}:{public_port}"
    print(f"Open the frontend at \033]8;;{public_url}\033\\{public_url}\033]8;;\033\\", flush=True)
    
    uvicorn.run(
        "communication.api:app",
        host=host,
        port=port,
        app_dir="src",
    )


if __name__ == "__main__":
    run_server()
