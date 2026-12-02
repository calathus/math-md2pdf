'use strict';
const $ = id => document.getElementById(id);
let filename = 'document';
let loadRequest = 0;
async function loadFile(f) {
  if (!f) return;
  const request = ++loadRequest;
  if (!/\.(md|markdown|txt)$/i.test(f.name)) {
    $('status').textContent = 'Choose a .md, .markdown or .txt file.'; return;
  }
  if (f.size > 1048576) { $('status').textContent = 'File exceeds 1 MiB.'; return; }
  try {
    const content = await f.text();
    if (request !== loadRequest) return;
    $('source').value = content;
    filename = f.name.replace(/\.[^.]+$/, '') || 'document';
    $('error').hidden = true;
    $('status').textContent = `Loaded ${f.name}`;
  } catch { if (request === loadRequest) $('status').textContent = 'Could not read the selected file.'; }
}
$('file').addEventListener('change', () => loadFile($('file').files[0]));
// Handle file drops anywhere on the page, without hijacking text drags.
let dragDepth = 0;
const isFileDrag = e => Array.from(e.dataTransfer?.types || []).includes('Files');
const clearDrag = () => { dragDepth = 0; $('drop-zone').classList.remove('drag-active'); };
window.addEventListener('dragenter', e => {
  if (!isFileDrag(e)) return;
  e.preventDefault(); dragDepth++; $('drop-zone').classList.add('drag-active');
});
window.addEventListener('dragover', e => {
  if (!isFileDrag(e)) return;
  e.preventDefault(); e.dataTransfer.dropEffect = 'copy';
  $('drop-zone').classList.add('drag-active');
});
window.addEventListener('dragleave', e => {
  if (!isFileDrag(e)) return;
  dragDepth = Math.max(0, dragDepth - 1);
  if (!dragDepth) clearDrag();
});
window.addEventListener('drop', e => {
  if (!isFileDrag(e) && !e.dataTransfer?.files?.length) return;
  e.preventDefault(); clearDrag();
  const files = e.dataTransfer.files;
  if (files.length !== 1) { $('status').textContent = 'Drop one Markdown file at a time.'; return; }
  $('file').value = '';
  loadFile(files[0]);
});
window.addEventListener('blur', clearDrag);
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
