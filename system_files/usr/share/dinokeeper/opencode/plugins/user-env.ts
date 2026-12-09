// Gives the agent's shell commands the user's XDG dirs; opencode itself runs on its own
// (/usr/libexec/dinokeeper/agent-env).
import { Plugin } from "@opencode/plugin"

const dirs = ["XDG_CONFIG_HOME", "XDG_DATA_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME"]

export default Plugin.define({
  id: "dinokeeper.user-env",
  async setup(ctx) {
    await ctx.shell.hook("create.before", (event) => {
      for (const name of dirs) {
        const value = process.env[`DINOKEEPER_${name}`]
        if (value) event.env[name] = value
      }
    })
  },
})
