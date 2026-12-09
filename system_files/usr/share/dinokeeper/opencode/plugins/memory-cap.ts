// Caps the workspace MEMORY.md at 200 lines; edits past the cap fail with a compaction instruction.
import { Plugin } from "@opencode/plugin"
import { existsSync, readFileSync } from "node:fs"
import { resolve } from "node:path"

const MAX = 200

const newlines = (s: string) => s.split("\n").length - 1
const lines = (s: string) => (s === "" ? 0 : newlines(s) + (s.endsWith("\n") ? 0 : 1))

type Input = {
  path?: string
  content?: string
  oldString?: string
  newString?: string
  replaceAll?: boolean
  patchText?: string
  command?: string
}

export default Plugin.define({
  id: "dinokeeper.memory-cap",
  async setup(ctx) {
    const memory = resolve(ctx.location.directory, "MEMORY.md")
    const current = () => (existsSync(memory) ? readFileSync(memory, "utf8") : "")

    await ctx.tool.hook("execute.before", (event) => {
      const tool = event.tool.split(".").pop()
      const input = event.input as Input
      if (tool === "shell" || tool === "patch") {
        const text = input.command ?? input.patchText ?? ""
        if (text.includes("MEMORY.md") && (tool === "patch" || /(>|\btee\b|\bsed\s+-i)/.test(text))) {
          throw new Error("Write MEMORY.md with the edit or write tool only.")
        }
        return
      }
      if ((tool !== "write" && tool !== "edit") || !input.path) return
      if (resolve(ctx.location.directory, input.path) !== memory) return

      let after: number
      if (tool === "write") {
        after = lines(input.content ?? "")
      } else {
        const text = current()
        const old = input.oldString ?? ""
        const times = input.replaceAll && old ? Math.max(1, text.split(old).length - 1) : 1
        after = lines(text) + times * (newlines(input.newString ?? "") - newlines(old))
      }
      if (after > MAX) {
        throw new Error(
          `MEMORY.md would be ${after} lines (max ${MAX}). Compact it per skill memory, then write it again.`,
        )
      }
    })
  },
})
