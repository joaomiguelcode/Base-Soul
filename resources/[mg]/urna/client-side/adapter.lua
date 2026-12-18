Adapter = {}

RPC.register('urn.input', function(title, fields)
  local input = lib.inputDialog(title, fields)
  if not input then return end
  return input
end)
