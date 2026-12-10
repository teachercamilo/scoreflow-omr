FROM python:3.10-slim

# Instalar Java 17 y dependencias gráficas necesarias para Audiveris en modo headless
RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-17-jre-headless \
    wget \
    unzip \
    libfreetype6 \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

# Descargar y extraer Audiveris 5.3.1 (estable para CLI/Batch)
WORKDIR /opt
RUN wget -q https://github.com/Audiveris/audiveris/releases/download/5.3.1/Audiveris-5.3.1.zip \
    && unzip -q Audiveris-5.3.1.zip \
    && rm Audiveris-5.3.1.zip \
    && chmod +x /opt/Audiveris-5.3.1/bin/Audiveris

# Instalar FastAPI y Uvicorn
WORKDIR /app
RUN pip install --no-cache-dir fastapi uvicorn python-multipart

COPY app.py /app/app.py

# Hugging Face Spaces expone por defecto el puerto 7860
EXPOSE 7860

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "7860"]
