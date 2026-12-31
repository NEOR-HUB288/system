import http from "node:http";
import { completeJob, dequeueJob } from "./queue.js";

export function startBridgeServer(port = 16384): http.Server {
  const server = http.createServer((req, res) => {
    const url = new URL(req.url ?? "/", `http://${req.headers.host}`);

    if (req.method === "GET" && url.pathname === "/poll") {
      const job = dequeueJob();
      if (!job) {
        res.writeHead(204);
        res.end();
        return;
      }

      res.writeHead(200, { "Content-Type": "application/json" });
      res.end(JSON.stringify(job));
      return;
    }

    if (req.method === "POST" && url.pathname === "/result") {
      let body = "";
      req.on("data", (chunk) => {
        body += chunk;
      });
      req.on("end", () => {
        try {
          const data = JSON.parse(body) as {
            id: string;
            ok: boolean;
            result?: string;
            error?: string;
          };
          const found = completeJob(data.id, data.ok, data.result, data.error);
          res.writeHead(found ? 200 : 404, { "Content-Type": "application/json" });
          res.end(JSON.stringify({ received: found }));
        } catch {
          res.writeHead(400);
          res.end("Invalid JSON");
        }
      });
      return;
    }

    res.writeHead(404);
    res.end();
  });

  server.listen(port, "127.0.0.1", () => {
    console.error(`[Bridge] Escutando em http://127.0.0.1:${port}`);
  });

  return server;
}
