FROM eclipse-temurin:17-jre-jammy

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    curl \
    unzip \
    jq \
    libfreetype6 \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN ZIP_URL=$(curl -s https://api.github.com/repos/Audiveris/audiveris/releases/latest | jq -r '.assets[] | select(.name | endswith(".zip")) | .browser_download_url' | head -n 1) \
    && echo "Descargando: $ZIP_URL" \
    && curl -fSL --retry 3 "$ZIP_URL" -o audiveris.zip \
    && unzip -q audiveris.zip \
    && rm audiveris.zip \
    && ln -s $(find /opt -maxdepth 3 -type f -name "Audiveris" | head -n 1) /usr/local/bin/audiveris \
    && chmod +x /usr/local/bin/audiveris

WORKDIR /app
RUN pip3 install --no-cache-dir --break-system-packages fastapi uvicorn python-multipart

COPY app.py /app/app.py

EXPOSE 10000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "10000"]
