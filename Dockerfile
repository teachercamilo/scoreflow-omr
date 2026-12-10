FROM eclipse-temurin:17-jre-jammy

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    curl \
    unzip \
    libfreetype6 \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN curl -fSL --retry 3 https://github.com/Audiveris/audiveris/releases/download/5.3.1/Audiveris-5.3.1.zip -o audiveris.zip \
    && unzip -q audiveris.zip \
    && rm audiveris.zip \
    && chmod +x /opt/Audiveris-5.3.1/bin/Audiveris

WORKDIR /app
RUN pip3 install --no-cache-dir --break-system-packages fastapi uvicorn python-multipart

COPY app.py /app/app.py

EXPOSE 10000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "10000"]
