FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DATA_DIR=/data \
    PORT=5000

WORKDIR /app

# dependencies pehle, taake Docker is layer ko cache kare
COPY DevOps-LabMid/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY DevOps-LabMid/app.py .
COPY DevOps-LabMid/templates/ templates/
COPY DevOps-LabMid/tests/ tests/

# app ko root ke bajaye normal user se chalayein
RUN useradd --create-home appuser && mkdir /data && chown appuser /data
USER appuser

EXPOSE 5000
CMD ["python", "app.py"]
