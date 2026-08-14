# Docker Wine VNC

通用的 Wine + KasmVNC 基础镜像，可直接运行挂载的 Windows 软件，也可以作为其他项目的基础镜像。镜像不包含任何业务软件。

## 直接运行 GHCR 镜像

```bash
cd ~/wine-vnc
mkdir -p apps config
APP_EXE=/apps/MyApp/MyApp.exe docker compose up -d
```

把 Windows 程序目录放进 `~/wine-vnc/apps/`。例如 `~/wine-vnc/apps/MyApp/MyApp.exe` 会映射为容器内的 `/apps/MyApp/MyApp.exe`。也可以传入参数：

```bash
APP_EXE=/apps/MyApp/MyApp.exe APP_ARGS='--config /apps/MyApp/config.json' docker compose up -d
```

浏览器访问 `http://127.0.0.1:3080`，默认用户为 `wine`，密码为 `wine123456`。运行数据和 Wine prefix 持久化在 `./config`。修改 `KASMVNC_PASSWORD` 可更换密码。

停止服务：

```bash
docker compose down
```

## 本地构建（可选）

默认 Compose 使用已经发布的镜像，不需要构建。如果要修改 Dockerfile 或制作本地派生镜像：

```bash
./build.sh
docker compose -f compose.yml -f compose.build.yml up -d
```

## 作为其他项目的基础镜像

```dockerfile
FROM ghcr.io/lyj0309/docker-wine-vnc:latest
COPY my-app/ /opt/my-app/
COPY start-my-app.sh /usr/local/bin/start-my-app.sh
RUN chmod +x /usr/local/bin/start-my-app.sh
```

派生项目保留 `/init` 作为入口，并在启动脚本中使用 `WINEPREFIX=/config/wineprefix`。基础镜像同时包含 Wine 64 位和 32 位运行支持，适合 Electron、Qt 和传统 32 位 Windows 客户端。

## English

Docker Wine VNC is a reusable Wine + KasmVNC base image. It can run a mounted Windows application directly, or serve as the base image for another project. No application-specific software is included.

### Run the published image

```bash
cd ~/wine-vnc
mkdir -p apps config
APP_EXE=/apps/MyApp/MyApp.exe docker compose up -d
```

Place the Windows application directory under `~/wine-vnc/apps/`. The host path `apps/MyApp/MyApp.exe` is available inside the container as `/apps/MyApp/MyApp.exe`. Optional arguments can be supplied with `APP_ARGS`.

Open `http://127.0.0.1:3080` in a browser. The default KasmVNC credentials are `wine` / `wine123456`; set `KASMVNC_PASSWORD` to change the password. Persistent Wine data is stored in `./config`.

### Build locally (optional)

The default Compose file pulls `ghcr.io/lyj0309/docker-wine-vnc:latest`, so no build is required. To build from the Dockerfile, run `./build.sh` and then use `docker compose -f compose.yml -f compose.build.yml up -d`.

### Use as a base image

```dockerfile
FROM ghcr.io/lyj0309/docker-wine-vnc:latest
COPY my-app/ /opt/my-app/
```

The image keeps `/init` as its entrypoint and includes both 64-bit and 32-bit Wine support for Qt, Electron, and legacy Windows applications.
