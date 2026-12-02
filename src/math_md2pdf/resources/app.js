'use strict';
const $ = id => document.getElementById(id);
let filename = 'document';
$('file').addEventListener('change', async () => {
  const f = $('file').files[0];
  if (!f) return;
  if (f.size > 1048576) { $('status').textContent = 'File exceeds 1 MiB.'; return; }
  try { $('source').value = await f.text(); filename = f.name.replace(/\.[^.]+$/, '') || 'document'; $('status').textContent = `Loaded ${f.name}`; }
  catch { $('status').textContent = 'Could not read the selected file.'; }
});
async function convert(format) {
  const source = $('source').value;
  if (!source.trim()) { $('status').textContent = 'Enter or select Markdown first.'; return; }
  const query = new URLSearchParams();
  for (const id of ['paper', 'font', 'margin']) query.set(id, $(id).value);
  for (const id of ['normalize', 'toc', 'number_sections']) query.set(id, $(id).checked ? '1' : '0');
  $('pdf').disabled = $('tex').disabled = true;
  $('status').textContent = 'Converting…'; $('error').hidden = true;
  try {
    const response = await fetch('/api/' + (format === 'pdf' ? 'convert' : 'latex') + '?' + query,
      {method:'POST', headers:{'Content-Type':'text/markdown; charset=utf-8','X-Math-Md2pdf':'1'}, body:source});
    if (!response.ok) {
      const error = await response.json(); throw new Error(error.error || `HTTP ${response.status}`);
    }
    const blob = await response.blob();
    const url = URL.createObjectURL(blob); const a = document.createElement('a');
    a.href=url; a.download=filename+'.'+format; document.body.appendChild(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 30000);
    $('status').textContent = 'Generated ' + filename + '.' + format + (response.headers.has('X-Conversion-Warnings') ? ' (compiler warnings; inspect output and server log).' : '.');
  } catch(e) { $('status').textContent = 'Conversion failed.'; $('error').textContent=e.message; $('error').hidden=false; }
  finally { $('pdf').disabled = $('tex').disabled = false; }
}
$('pdf').addEventListener('click', () => convert('pdf'));
$('tex').addEventListener('click', () => convert('tex'));
