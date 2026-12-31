import { McpServer } from "@modelcontextprotocol/server";
import { registerScriptTools } from "./scripts.js";
import { registerRemoteTools } from "./remotes.js";
import { registerConsoleTools } from "./console.js";

export function registerAllTools(server: McpServer) {
  registerScriptTools(server);
  registerRemoteTools(server);
  registerConsoleTools(server);
}