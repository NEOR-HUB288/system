import { McpServer } from "@modelcontextprotocol/server";
import { z } from "zod";
import { enqueueJob } from "../bridge/queue.js";
import * as luau from "../luau/templates.js";

const READ_ONLY = { readOnlyHint: true };

async function runTool(tool: string, source: string) {
  try {
    const output = await enqueueJob(tool, source);
    return { content: [{ type: "text" as const, text: output }] };
  } catch (err) {
    return {
      isError: true,
      content: [{ type: "text" as const, text: (err as Error).message }],
    };
  }
}

export function registerRemoteTools(server: McpServer) {
  server.registerTool(
    "list_remotes",
    {
      description: "Lista RemoteEvent, RemoteFunction e UnreliableRemoteEvent únicos acessíveis ao cliente.",
      inputSchema: z.object({
        incluirInternos: z.boolean().default(false).describe("Incluir remotes padrão do chat do Roblox"),
      }),
      annotations: READ_ONLY,
    },
    async ({ incluirInternos }) => runTool("list_remotes", luau.listRemotes(incluirInternos))
  );

  server.registerTool(
    "remote_spy",
    {
      description: "Controla ou lê o log de chamadas FireServer/InvokeServer no cliente.",
      inputSchema: z.object({
        acao: z.enum(["start", "stop", "log", "clear"]),
      }),
      annotations: READ_ONLY,
    },
    async ({ acao }) => runTool("remote_spy", luau.remoteSpy(acao))
  );
}