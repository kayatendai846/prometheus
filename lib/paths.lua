-- Filesystem paths used by the Prometheus runtime on Windows.
--
-- Separate module so the installer, updater and CLI resolve the same
-- directories without duplicating the platform assumptions.

local M = {}

M.PRODUCT = "Prometheus"
M.VENDOR  = "Prometheus"

local function join(...)
    return table.concat({...}, "\\")
end

function M.localappdata()
    return os.getenv("LOCALAPPDATA") or (os.getenv("USERPROFILE") or ".") .. "\\AppData\\Local"
end

function M.programfiles()
    return os.getenv("ProgramFiles") or "C:\\Program Files"
end

function M.install_dir()
    return join(M.programfiles(), M.VENDOR, M.PRODUCT)
end

function M.data_dir()  return join(M.localappdata(), M.PRODUCT)           end
function M.cache_dir() return join(M.localappdata(), M.PRODUCT, "cache")  end
function M.log_dir()   return join(M.localappdata(), M.PRODUCT, "logs")   end

function M.ensure_dirs()
    for _, d in ipairs({ M.data_dir(), M.cache_dir(), M.log_dir() }) do
        os.execute(('mkdir "%s" 2>nul'):format(d))
    end
end

return M
