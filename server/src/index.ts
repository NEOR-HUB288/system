import { McpServer } from "@modelcontextprotocol/server";
import { StdioServerTransport } from "@modelcontextprotocol/server/stdio";
import { startBridgeServer } from "./bridge/httpServer.js";
import { registerAllTools } from "./tools/index.js";

async function main() {
  startBridgeServer(16384);

  const server = new McpServer({
    name: "roblox-client-mcp",
    version: "1.0.0",
  });

  registerAllTools(server);

  const transport = new StdioServerTransport();
  await server.connect(transport);
}

main().catch((err) => {
  console.error("Erro fatal no servidor MCP:", err);
  process.exit(1);
});