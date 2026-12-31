import { randomUUID } from "node:crypto";

export interface Job {
  id: string;
  tool: string;
  source: string;
}

interface PendingJob {
  job: Job;
  resolve: (result: string) => void;
  reject: (err: Error) => void;
  timer: NodeJS.Timeout;
}

const queue: Job[] = [];
const pending = new Map<string, PendingJob>();

export function enqueueJob(tool: string, source: string, timeoutMs = 15000): Promise<string> {
  const id = randomUUID();
  const job: Job = { id, tool, source };

  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      pending.delete(id);
      const idx = queue.findIndex((j) => j.id === id);
      if (idx !== -1) queue.splice(idx, 1);
      reject(new Error(`Timeout (${timeoutMs}ms) aguardando resposta do Roblox para "${tool}".`));
    }, timeoutMs);

    pending.set(id, { job, resolve, reject, timer });
    queue.push(job);
  });
}

export function dequeueJob(): Job | undefined {
  return queue.shift();
}

export function completeJob(id: string, ok: boolean, result?: string, error?: string): boolean {
  const entry = pending.get(id);
  if (!entry) return false;

  clearTimeout(entry.timer);
  pending.delete(id);

  if (ok) {
    entry.resolve(result ?? "");
  } else {
    entry.reject(new Error(error || "Erro desconhecido na execução Luau."));
  }
  return true;
}