FROM eclipse-temurin:17-jre-jammy

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    curl \
    libfreetype6 \
    fontconfig \
    libxext6 \
    libxrender1 \
    libxtst6 \
    libxi6 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN curl -fSL -A "Mozilla/5.0" "https://github.com/Audiveris/audiveris/releases/download/5.3.1/Audiveris-5.3.1-ubuntu22.04-x86_64.deb" -o audiveris.deb \
    && apt-get update && apt-get install -y ./audiveris.deb \
    && rm -rf /tmp/audiveris.deb /var/lib/apt/lists/* \
    && ln -sf /opt/audiveris/bin/Audiveris /usr/local/bin/audiveris

WORKDIR /app
RUN pip3 install --no-cache-dir --break-system-packages fastapi uvicorn python-multipart

COPY app.py /app/app.py

EXPOSE 10000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "10000"]
