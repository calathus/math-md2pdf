-- Compatibility filter for math escaped by Markdown exporters.
-- Applied only to Pandoc Math nodes, not prose or code blocks.
function Math(el)
  el.text = el.text
    :gsub('\\_', '_')
    :gsub('\\%(', '(')
    :gsub('\\%)', ')')
    :gsub('\\%[', '[')
    :gsub('\\%]', ']')
    :gsub('\\<', '<')
    :gsub('\\>', '>')
    :gsub('\\%*', '*')
    :gsub(string.char(2), '')
  return el
end
