-- ls-style inline metadata: permissions, owner, size, modified time.
function Linemode:ls_equivalent()
  local perms = self._file.cha:perm() or "-"
  local user = ya.user_name and ya.user_name(self._file.cha.uid) or tostring(self._file.cha.uid)

  local mtime = math.floor(self._file.cha.mtime or 0)
  if mtime == 0 then
    mtime = ""
  elseif os.date("%Y", mtime) == os.date("%Y") then
    mtime = os.date("%b %d %H:%M", mtime)
  else
    mtime = os.date("%b %d  %Y", mtime)
  end

  local size = self._file:size()
  if size then
    size = ya.readable_size(size) or "-"
  else
    local folder = cx.active:history(self._file.url)
    size = folder and tostring(#folder.files) or "-"
  end

  return string.format("%s %s %6s %s", perms, user, size, mtime)
end
