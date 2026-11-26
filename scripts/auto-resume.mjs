#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PROJECT_DIR = path.resolve(__dirname, "..");
const TASKS_FILE = path.join(PROJECT_DIR, "STATE", "TASKS.json");
const LOG_FILE = path.join(PROJECT_DIR, "STATE", "resume.log");
const PROMPT =
  "Đọc STATE/CHECKPOINT.md và STATE/TASKS.json, tiếp tục thực hiện chính xác từ task chưa hoàn thành tiếp theo và giữ nguyên cơ chế checkpoint.";

fs.mkdirSync(path.dirname(LOG_FILE), { recursive: true });

function log(msg) {
  const line = `[${new Date().toISOString()}] ${msg}\n`;
  process.stdout.write(line);
  fs.appendFileSync(LOG_FILE, line);
}

function isAllCompleted() {
  try {
    const data = JSON.parse(fs.readFileSync(TASKS_FILE, "utf8"));
    return data.all_completed === true;
  } catch {
    return false;
  }
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function checkAgyReady() {
  const res = spawnSync("agy", ["-p", "Reply only: OK", "--print-timeout", "30s"], {
    cwd: PROJECT_DIR,
    encoding: "utf8",
  });
  return res.status === 0;
}

async function main() {
  log(`Auto-resume (Node) started in ${PROJECT_DIR}`);

  while (true) {
    if (isAllCompleted()) {
      log("ALL_COMPLETED=true in STATE/TASKS.json. Exiting.");
      process.exit(0);
    }

    log("Invoking agy to resume from checkpoint...");
    const res = spawnSync(
      "agy",
      ["--dangerously-skip-permissions", "--mode", "auto", "-p", PROMPT],
      { cwd: PROJECT_DIR, encoding: "utf8" }
    );

    const output = `${res.stdout || ""}\n${res.stderr || ""}`;
    fs.appendFileSync(LOG_FILE, output + "\n");
    log(`agy exited with status ${res.status}`);

    if (isAllCompleted()) {
      log("ALL_COMPLETED=true after run. Exiting.");
      process.exit(0);
    }

    if (/rate.?limit|quota|429|resource_exhausted|too many requests|usage limit/i.test(output)) {
      log("Rate-limit detected. Polling every 5 minutes until reset...");
      while (true) {
        await sleep(5 * 60 * 1000);
        log("Pinging agy...");
        if (checkAgyReady()) {
          log("Limits reset! Resuming...");
          break;
        }
        log("Still limited. Waiting another 5 minutes...");
      }
    } else {
      log("Non-rate-limit exit. Waiting 60s before retry...");
      await sleep(60 * 1000);
    }
  }
}

main();
