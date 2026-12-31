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
      description: "Lista LocalScripts e ModuleScripts do jogo com paginação e filtro opcional.",
      inputSchema: z.object({
        busca: z.string().optional().describe("Filtro parcial por nome/caminho (ex: Playerinfobar)"),
        pagina: z.number().int().min(1).default(1),
        limite: z.number().int().min(1).max(300).default(150),
        incluirInternos: z.boolean().default(false).describe("Incluir PlayerModule/ChatScript nativos do Roblox"),
      }),
      annotations: READ_ONLY,
    },
    async ({ busca, pagina, limite, incluirInternos }) =>
      runTool("list_scripts", luau.listScripts(busca, pagina, limite, incluirInternos))
  );

  server.registerTool(
    "read_script",
    {
      description: "Lê um intervalo de linhas numeradas de um script local.",
      inputSchema: z.object({
        caminho: z.string().describe("Caminho completo da instância"),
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
        incluirInternos: z.boolean().default(false),
      }),
      annotations: READ_ONLY,
    },
    async ({ regex, incluirInternos }) => runTool("grep_scripts", luau.grepScripts(regex, incluirInternos))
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
