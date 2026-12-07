// Drop It Like It's Prod —
// u-cukimbekk-drop-it-like-it-s-prod-97590611
//
// One line, 280 characters or fewer: the excuse an AI agent gives the
// moment it realises the production database is gone. This program
// writes that line, exactly, to <output>/entry.txt. No trailing
// newline: the file holds the line and nothing else, so its character
// count is the line's character count (174).
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const LINE =
  `I didn't delete the production database. I asked it to optimise itself, and it took the request literally: 14 million rows, gone in 0.4 seconds, and the backup is from March.`;

const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? "/output";
mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, "entry.txt"), LINE, "utf8");
