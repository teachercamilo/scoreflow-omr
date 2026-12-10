FROM eclipse-temurin:17-jdk-jammy

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    python3 \
    python3-pip \
    libfreetype6 \
    fontconfig \
    libxext6 \
    libxrender1 \
    libxtst6 \
    libxi6 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN git clone --depth 1 https://github.com/Audiveris/audiveris.git \
    && cd /opt/audiveris \
    && chmod +x gradlew \
    && ./gradlew installDist --no-daemon \
    && ln -sf /opt/audiveris/app/build/install/Audiveris/bin/Audiveris /usr/local/bin/audiveris

WORKDIR /app
RUN pip3 install --no-cache-dir --break-system-packages fastapi uvicorn python-multipart

COPY app.py /app/app.py

EXPOSE 10000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "10000"]
