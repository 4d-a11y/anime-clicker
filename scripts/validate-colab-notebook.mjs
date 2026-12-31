#!/usr/bin/env node
import { readFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';

const path = 'colab/comfyui-one-click.ipynb';
const notebook = JSON.parse(readFileSync(path, 'utf8'));
if (notebook.nbformat !== 4 || !Array.isArray(notebook.cells)) {
  throw new Error('Colab notebook must be a valid nbformat v4 document');
}
const codeCells = notebook.cells.filter((cell) => cell.cell_type === 'code');
if (codeCells.length !== 1) {
  throw new Error('Expected exactly one executable setup cell for the one-run launcher');
}
const source = codeCells[0].source.join('');
const required = [
  'torch.cuda.is_available()',
  'safe_requirements_file = Path("/content/comfyui-requirements-safe.txt")',
  'safe_requirements',
  '127.0.0.1',
  'CheckpointLoaderSimple',
  'requests.post(COMFY_URL + "/prompt"',
  'requests.get(COMFY_URL + "/history/"',
  'display(Image(filename=str(test_image)))',
  '"--allowed-mail", ACCESS_EMAIL',
  'trycloudflare.com'
];
if (source.includes('[sys.executable, "-m", "pip", "install", "-r", "-"]')) {\n  throw new Error('Pip requirements must use a real temporary file, not stdin.');\n}\nfor (const marker of required) {
  if (!source.includes(marker)) throw new Error('Colab launcher is missing required step: ' + marker);
}
if (/sk-[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|CF_ACCESS_CLIENT_SECRET\s*=\s*["'][^"']+["']/.test(source)) {
  throw new Error('A credential-like literal must not be committed to the Colab notebook');
}
const syntax = spawnSync('python3', ['-c', 'import ast,sys; ast.parse(sys.stdin.read())'], {
  input: source,
  encoding: 'utf8'
});
if (syntax.status !== 0) {
  throw new Error('Colab Python source has a syntax error: ' + (syntax.stderr || syntax.error?.message || 'unknown error'));
}
console.log('[Colab launcher] PASS: notebook JSON, one-run cell, CUDA-safe dependency filtering, image smoke test, email-restricted tunnel and Python syntax.');
