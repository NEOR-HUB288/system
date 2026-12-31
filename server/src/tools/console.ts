import { McpServer } from "@modelcontextprotocol/server";
import { z } from "zod";
import { enqueueJob } from "../bridge/queue.js";
import * as luau from "../luau/templates.js";

const READ_ONLY = { readOnlyHint: true };

export function registerConsoleTools(server: McpServer) {
  server.registerTool(
    "get_console",
    {
      description: "Retorna as últimas n linhas do output local do cliente.",
      inputSchema: z.object({
        n: z.number().int().min(1).max(500).default(50),
      }),
      annotations: READ_ONLY,
    },
    async ({ n }) => {
      try {
        const output = await enqueueJob("get_console", luau.getConsole(n));
        return { content: [{ type: "text" as const, text: output }] };
      } catch (err) {
        return {
          isError: true,
          content: [{ type: "text" as const, text: (err as Error).message }],
        };
      }
    }
  );
}