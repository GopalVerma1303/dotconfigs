return {
	{
		"coder/claudecode.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			terminal_cmd = nil, -- uses default terminal
			auto_start = true,
		},
		keys = {
			{ "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude Code" },
			{ "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude Code" },
			{ "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = { "n", "v" }, desc = "Send to Claude Code" },
		},
	},
}
