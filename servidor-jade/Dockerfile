FROM debian:bookworm-slim AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip
RUN curl -fLsS --retry 3 https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip -o /tmp/editor.zip && unzip -p /tmp/editor.zip Godot_v4.8-stable_linux.x86_64 >/godot && echo '282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a  /godot' | sha256sum -c - && chmod 755 /godot
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++6 libfontconfig1 libx11-6 libxcursor1 libxinerama1 libxrandr2 libxi6 libgl1 libasound2 ca-certificates util-linux && rm -rf /var/lib/apt/lists/*
COPY --from=fetch /godot /usr/bin/godot
WORKDIR /app
COPY *.gd project.godot ./
COPY servidor/server.gd servidor/server.gd
COPY backup-pre120.sh backup-pre120.sh
ENV XDG_DATA_HOME=/data HOME=/tmp JADE_DEPLOY=railway
ENTRYPOINT ["sh","-ec","test -d /data && sh /app/backup-pre120.sh /data && chown 10001:10001 /data && exec setpriv --reuid=10001 --regid=10001 --clear-groups godot --headless --max-fps 60 --single-threaded-scene --script servidor/server.gd"]
