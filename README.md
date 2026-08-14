# wine-vnc

通用的 Wine + KasmVNC 基础镜像，不包含任何业务软件。其他项目可以直接基于 `wine-vnc:local` 添加自己的 Windows 程序和启动脚本。

## 构建和运行

```bash
cd ~/wine-vnc
chmod +x build.sh
./build.sh
docker compose up -d
```

浏览器访问 `http://127.0.0.1:3080`，默认 KasmVNC 用户名为 `wine`，密码为 `wine123456`。运行数据和 Wine prefix 持久化在 `./config`。

## 作为其他项目的基础

```dockerfile
FROM wine-vnc:local
COPY my-app/ /opt/my-app/
COPY start-my-app.sh /usr/local/bin/start-my-app.sh
RUN chmod +x /usr/local/bin/start-my-app.sh
```

派生项目保留 `/init` 作为入口，并在自己的启动脚本中使用 `WINEPREFIX=/config/wineprefix`。基础镜像同时包含 Wine 64 位和 32 位运行支持，适合 Electron、Qt 和传统 32 位 Windows 客户端。
