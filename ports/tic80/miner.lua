-- 83 scanlines in unused map RAM. TIC screen pitch is 120 bytes.
local function cavern_cache(save)
 for j=0,82 do
  local screen=(Y+11+j)*120+X//2
  local cache=0x8000+j*64
  if save then memcpy(cache,screen,64) else memcpy(screen,cache,64) end
 end
end
