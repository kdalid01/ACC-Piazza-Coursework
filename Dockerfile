# Official Python image.
FROM python:3.14-slim

# Working directory is inside the container.
WORKDIR /app

# Installing the required Python libraries.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Creating the directory for persistent SQLite storage.
RUN mkdir -p /data

# Copy the Piazza application source code.
COPY *.py ./
COPY routers/ ./routers/

# The port used by the application.
EXPOSE 8000

# Start the FastAPI application using Uvicorn.
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
