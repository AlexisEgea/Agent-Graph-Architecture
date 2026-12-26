FROM python:3.12-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/app/src:/app/src/backend
ENV COMMUNICATION_HOST=0.0.0.0
ENV COMMUNICATION_PORT=8080
ENV COMMUNICATION_PUBLIC_HOST=127.0.0.1
ENV COMMUNICATION_PUBLIC_PORT=8080

COPY infra/requirements.txt ./infra/requirements.txt
RUN pip install --no-cache-dir -r infra/requirements.txt

COPY infra/env ./infra/env
COPY src ./src

EXPOSE 8080

CMD ["python", "src/communication/main.py"]
