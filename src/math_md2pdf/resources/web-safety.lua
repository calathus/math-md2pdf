-- Reduce the web input surface; this is not a security sandbox for TeX.
function Pandoc(doc)
  doc.meta = {} -- do not accept user-controlled Pandoc/LaTeX metadata on the web
  return doc:walk({
    Image = function() error('Images are not supported by the LAN converter; use the local CLI.') end,
    RawInline = function() error('Raw inline content is disabled on the web.') end,
    RawBlock = function() error('Raw block content is disabled on the web.') end
  })
end
