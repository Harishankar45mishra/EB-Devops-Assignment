const http = require("http");
const os = require("os");

const PORT = Number(process.env.PORT || 3000);
const appName = process.env.APP_NAME || "unknown";
const version = process.env.VERSION || "unknown";

const server = http.createServer((req, res) => {
  if (req.url === "/") {
    const body = JSON.stringify({
      app: appName,
      version,
      pod: os.hostname(),
    });

    res.writeHead(200, {
      "Content-Type": "application/json",
      "Content-Length": Buffer.byteLength(body),
    });
    res.end(body);
    return;
  }

  if (req.url === "/healthz") {
    res.writeHead(200, { "Content-Type": "text/plain; charset=utf-8" });
    res.end("ok");
    return;
  }

  res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
  res.end("not found\n");
});

server.listen(PORT, () => {
  console.log(`Server listening on port ${PORT}`);
});

const shutdown = (signal) => {
  console.log(`Received ${signal}. Shutting down gracefully...`);

  server.close(() => {
    console.log("HTTP server closed.");
    process.exit(0);
  });
};

process.on("SIGINT", () => shutdown("SIGINT"));
process.on("SIGTERM", () => shutdown("SIGTERM"));
