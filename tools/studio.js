// Talks to Roblox Studio through its own MCP server (stdio), for testing a build in Studio.
//   node tools/studio.js list
//   node tools/studio.js <tool> '<json args>'      (studio_id is filled in from build/studio-id.txt)
//   several at once: node tools/studio.js batch file.json   [[tool, args], ...]
const { spawn, execFileSync } = require('child_process');
const fs = require('fs'), path = require('path');
const bat = path.join(process.env.LOCALAPPDATA, 'Roblox', 'mcp.bat');
const idFile = path.join(__dirname, '..', 'build', 'studio-id.txt');
const outDir = path.join(__dirname, '..', 'build', 'shots');
const p = spawn('cmd.exe', ['/c', bat], { stdio: ['pipe', 'pipe', 'ignore'] });
let buf = '', n = 0; const wait = new Map();
p.stdout.on('data', (d) => {
  buf += d; let i;
  while ((i = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1);
    if (!line) continue;
    let m; try { m = JSON.parse(line); } catch { continue; }
    if (m.id && wait.has(m.id)) { wait.get(m.id)(m); wait.delete(m.id); }
  }
});
const rpc = (method, params) => new Promise((ok) => { const id = ++n; wait.set(id, ok); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n'); });
const note = (method, params) => p.stdin.write(JSON.stringify({ jsonrpc: '2.0', method, params }) + '\n');
async function call(name, args) {
  if (!('studio_id' in args) && name !== 'list_roblox_studios' && fs.existsSync(idFile)) args.studio_id = fs.readFileSync(idFile, 'utf8').trim();
  const r = await rpc('tools/call', { name, arguments: args });
  if (r.error) return console.log('ERROR', JSON.stringify(r.error));
  for (const c of r.result.content ?? []) {
    if (c.type === 'text') console.log(c.text);
    else if (c.type === 'image') { fs.mkdirSync(outDir, { recursive: true }); const f = path.join(outDir, `shot-${Date.now()}.${(c.mimeType || 'image/png').split('/')[1]}`); fs.writeFileSync(f, Buffer.from(c.data, 'base64')); console.log('IMAGE', f); }
  }
}
// our Studio: the one with play.rbxl open (its id changes)
async function findOurs() {
  const r = await rpc('tools/call', { name: 'list_roblox_studios', arguments: {} });
  let l = [];
  try { l = JSON.parse(r.result.content[0].text).studios.filter((s) => s.name === 'play.rbxl'); } catch {}
  if (l.length === 1) fs.writeFileSync(idFile, l[0].id);
  return l.length === 1;
}
(async () => {
  await rpc('initialize', { protocolVersion: '2024-11-05', capabilities: {}, clientInfo: { name: 'build-tools', version: '1' } });
  note('notifications/initialized', {});
  if (process.argv[2] !== 'reload') for (let i = 0; i < 20 && !(await findOurs()); i++) await new Promise((r) => setTimeout(r, 500));   // (Studio takes a moment to be found)
  const [cmd, arg] = process.argv.slice(2);
  if (cmd === 'tools') { const r = await rpc('tools/list', {}); for (const t of r.result.tools) if (!arg || t.name.includes(arg)) console.log(t.name, '-', arg ? t.description + JSON.stringify(t.inputSchema.properties) : t.description.slice(0, 90)); }
  else if (cmd === 'list') await call('list_roblox_studios', {});
  else if (cmd === 'reload') {   // the Studio we started closed, and a new one started on a copy of build/game.rbxl, and played
    // (a new one each time: a Studio that opens one place after another only ever grows)
    const B = path.join(__dirname, '..', 'build'), pidFile = path.join(B, 'studio-pid.txt');
    const sh = (c) => execFileSync('powershell', ['-NoProfile', '-Command', c], { encoding: 'utf8' }).trim();
    if (fs.existsSync(pidFile)) {
      const pid = +fs.readFileSync(pidFile, 'utf8');
      // only if it's still the one we started, on a place of ours
      sh(`$p = Get-CimInstance Win32_Process -Filter "ProcessId=${pid}"; if ($p -and $p.Name -eq 'RobloxStudioBeta.exe' -and $p.CommandLine -like '*PIXEL_TRIGGER*build*') { Stop-Process -Id ${pid} -Force }`);
      await new Promise((r) => setTimeout(r, 1500));
    }
    fs.copyFileSync(path.join(B, 'game.rbxl'), path.join(B, 'play.rbxl'));
    const exe = sh(`(Get-ChildItem "$env:LOCALAPPDATA\\Roblox\\Versions\\*\\RobloxStudioBeta.exe" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName`);
    fs.writeFileSync(pidFile, sh(`(Start-Process -FilePath '${exe}' -ArgumentList '"${path.join(B, 'play.rbxl')}"' -PassThru).Id`));
    fs.rmSync(idFile, { force: true });
    for (let i = 0; i < 70 && !fs.existsSync(idFile); i++) { await new Promise((r) => setTimeout(r, 500)); await findOurs(); }
    await call('start_stop_play', { is_start: true });
  }
  else if (cmd === 'luau') await call('execute_luau', { code: fs.readFileSync(arg, 'utf8'), datamodel_type: process.argv[4] || 'Edit', timeout: 60 });
  else if (cmd === 'batch') for (const [t, a] of JSON.parse(fs.readFileSync(arg, 'utf8'))) { if (t === 'sleep') await new Promise((r) => setTimeout(r, a)); else await call(t, a); }
  else await call(cmd, JSON.parse(arg || '{}'));
  p.kill(); process.exit(0);
})();
