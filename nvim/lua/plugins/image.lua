-- Render images inside Neovim instead of showing their raw bytes.
-- Needs the kitty terminal, plus ImageMagick for anything that is not a PNG.

local PNG_MAGIC = "\137PNG\r\n\26\n"

-- snacks trusts the ".png" extension and sends such files to kitty unconverted.
-- Kitty silently shows nothing when the file is really a JPEG/WebP. For those,
-- return a cached ".jpg" symlink, so that snacks converts them to a real PNG
-- (ImageMagick detects the true format from the contents).
local function fix_mislabeled_png(src)
	if type(src) ~= "string" or src:find("^%w%w+://") or not src:lower():find("%.png$") then
		return src
	end
	local path = vim.fn.fnamemodify(src, ":p")
	local fd = io.open(path, "rb")
	if not fd then
		return src
	end
	local magic = fd:read(#PNG_MAGIC)
	fd:close()
	local stat = vim.uv.fs_stat(path)
	if not magic or magic == PNG_MAGIC or not stat then
		return src
	end
	local dir = vim.fn.stdpath("cache") .. "/mislabeled-images"
	vim.fn.mkdir(dir, "p")
	-- mtime and size are in the name so that an edited image is converted again
	local key = table.concat({ path, stat.mtime.sec, stat.mtime.nsec, stat.size }, ":")
	local link = ("%s/%s.jpg"):format(dir, vim.fn.sha256(key):sub(1, 16))
	if not vim.uv.fs_lstat(link) then
		vim.uv.fs_symlink(path, link)
	end
	return vim.uv.fs_stat(link) and link or src
end

return {
	{
		"folke/snacks.nvim",
		opts = {
			image = { enabled = true },
		},
		config = function(_, opts)
			-- same as LazyVim's own config: let noice.nvim take over vim.notify
			local notify = vim.notify
			require("snacks").setup(opts)
			if LazyVim.has("noice.nvim") then
				vim.notify = notify
			end

			local convert = require("snacks.image.convert")
			local orig = convert.convert
			convert.convert = function(o)
				o.src = fix_mislabeled_png(o.src)
				return orig(o)
			end
		end,
	},
}
