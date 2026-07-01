import { exec } from "node:child_process";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	const notifyScript = `${process.env.HOME}/.local/bin/agent-notify.sh`;

	const setState = (state: string, tool: string = "", cmd: string = "") => {
		let command = `bash "${notifyScript}" pi "${state}"`;
		if (tool) {
			command += ` "${tool}"`;
			if (cmd) {
				// Escape quotes and dollar signs for bash argument safety
				const escapedCmd = cmd.replace(/"/g, '\\"').replace(/\$/g, '\\$');
				command += ` "${escapedCmd}"`;
			}
		}
		exec(command, (err) => {
			// ignore errors
		});
	};

	pi.on("session_start", () => {
		setState("running");
	});

	pi.on("agent_start", () => {
		setState("running");
	});

	pi.on("tool_call", (event) => {
		let cmd = "";
		if (event.input) {
			if (typeof event.input === "object") {
				cmd = event.input.command || event.input.path || JSON.stringify(event.input);
			} else {
				cmd = String(event.input);
			}
		}
		setState("needs-input", event.toolName, cmd);
	});

	pi.on("agent_end", () => {
		setState("done");
	});

	pi.on("session_shutdown", () => {
		setState("done");
	});
}
