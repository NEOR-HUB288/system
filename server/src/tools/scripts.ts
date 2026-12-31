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

export function registerScriptTools(server: McpServer) {
  server.registerTool(
    "list_scripts",
    {
      description: "Lista LocalScripts e ModuleScripts visíveis no cliente.",
      annotations: READ_ONLY,
    },
    async () => runTool("list_scripts", luau.listScripts())
  );

  server.registerTool(
    "read_script",
    {
      description: "Lê um intervalo de linhas numeradas de um script local.",
      inputSchema: z.object({
        caminho: z.string().describe("Caminho completo da instância (ex: Players.LocalPlayer.PlayerScripts.Main)"),
        de: z.number().int().min(1).default(1),
        ate: z.number().int().min(1).default(200),
      }),
      annotations: READ_ONLY,
    },
    async ({ caminho, de, ate }) => runTool("read_script", luau.readScript(caminho, de, ate))
  );

  server.registerTool(
    "grep_scripts",
    {
      description: "Busca padrões Lua/regex nos scripts locais (máx. 5 por script / 40 total).",
      inputSchema: z.object({
        regex: z.string().describe("Padrão de busca"),
      }),
      annotations: READ_ONLY,
    },
    async ({ regex }) => runTool("grep_scripts", luau.grepScripts(regex))
  );

  server.registerTool(
    "get_script_meta",
    {
      description: "Retorna ClassName, Parent, Enabled, RunContext, Attributes e nº de linhas.",
      inputSchema: z.object({
        caminho: z.string(),
      }),
      annotations: READ_ONLY,
    },
    async ({ caminho }) => runTool("get_script_meta", luau.getScriptMeta(caminho))
  );
}
