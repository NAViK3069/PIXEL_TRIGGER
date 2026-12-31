// node tools/sounds.js : the original's sounds as files, sounds/<name>.wav. The original makes them as it goes, with Web
// Audio (src/arena/sound.js); the same recipes are read from it here and worked out sample by sample. Roblox plays only
// what's been uploaded: see src/shared/SoundIds.luau.
const fs = require('fs'), path = require('path');
const from = process.env.PROJECTZ || 'E:/ProjectZ', out = path.join(__dirname, '..', 'sounds'), SR = 44100;
const src = fs.readFileSync(path.join(from, 'src/arena/sound.js'), 'utf8').replace(/\r\n/g, '\n');
let seed = 1;
const random = () => { seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648; };
const body = src.slice(src.indexOf('const gun = ('), src.indexOf('export const sound'));
const SOUNDS = new Function('rnd', body + '\nreturn SOUNDS;')((a, b) => (a + b) / 2);   // (each at the middle of its pitches: the game varies it)

// Web Audio's own filter (the frequency worked out afresh every few samples as it slides)
function coefs(type, f, q) {
  const w = 2 * Math.PI * Math.min(f, SR * 0.49) / SR, c = Math.cos(w), s = Math.sin(w), al = type === 'bandpass' ? s / (2 * q) : s / (2 * Math.pow(10, q / 20)), a0 = 1 + al;
  const b = type === 'lowpass' ? [(1 - c) / 2, 1 - c, (1 - c) / 2] : type === 'highpass' ? [(1 + c) / 2, -(1 + c), (1 + c) / 2] : [al, 0, -al];
  return [b[0] / a0, b[1] / a0, b[2] / a0, (-2 * c) / a0, (1 - al) / a0];
}
const env = (t, dur, level, attack) => (t < attack ? 0.0001 * Math.pow(level / 0.0001, t / attack) : level * Math.pow(0.0001 / level, (t - attack) / Math.max(1e-6, dur - attack)));
function render(life, make) {
  const buf = new Float64Array(Math.ceil((life + 0.1) * SR));
  const put = (at, dur, f) => { const i0 = Math.round(at * SR), n = Math.round(dur * SR); for (let i = 0; i < n && i0 + i < buf.length; i++) buf[i0 + i] += f(i / SR, i); };
  make({
    noise(_, { at = 0, dur = 0.1, level = 1, attack = 0.002, type = 'lowpass', from = 2000, to = from, q = 0.7 }) {
      let k = null, x1 = 0, x2 = 0, y1 = 0, y2 = 0;
      put(at, dur, (t, i) => {
        if (i % 16 === 0) k = coefs(type, from * Math.pow(Math.max(30, to) / from, t / dur), q);
        const x = random() * 2 - 1, y = k[0] * x + k[1] * x1 + k[2] * x2 - k[3] * y1 - k[4] * y2;
        x2 = x1; x1 = x; y2 = y1; y1 = y;
        return y * env(t, dur, level, attack);
      });
    },
    tone(_, { at = 0, dur = 0.15, level = 0.5, attack = 0.004, wave = 'sine', from = 440, to = from }) {
      let ph = 0;
      put(at, dur, (t) => {
        ph += from * Math.pow(Math.max(20, to) / from, t / dur) / SR;
        return (wave === 'sine' ? Math.sin(ph * 2 * Math.PI) : (2 / Math.PI) * Math.asin(Math.sin(ph * 2 * Math.PI))) * env(t, dur, level, attack);
      });
    },
  }, null);
  return buf;
}
function save(name, buf, trim = true) {
  let n = buf.length;
  if (trim) { while (n > 1000 && Math.abs(buf[n - 1]) < 0.0004) n--; }
  const b = Buffer.alloc(44 + n * 2);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
  let peak = 0;
  for (let i = 0; i < n; i++) { const v = Math.max(-1, Math.min(1, buf[i])); peak = Math.max(peak, Math.abs(v)); b.writeInt16LE(Math.round(v * 32767), 44 + i * 2); }
  fs.writeFileSync(path.join(out, name + '.wav'), b);
  return [peak, n / SR];
}
fs.mkdirSync(out, { recursive: true });
const list = [];
for (const [name, r] of Object.entries(SOUNDS)) {
  const b = render(r.life ?? 0.6, r.make);
  if (r.gun) for (let i = 0; i < b.length; i++) b[i] = Math.tanh(b[i] * 2.4) / Math.tanh(2.4);   // (a touch of grit on the guns)
  const [peak, len] = save(name, b);
  if (!(peak > 0.01)) throw new Error('nothing in ' + name);
  list.push(`${name} ${len.toFixed(2)} s, up to ${peak.toFixed(2)}`);
}
// the music: four soft chords, eight seconds each, one fading into the next, made to go round
{
  const CH = [[110, 164.8, 220, 261.6], [87.3, 174.6, 220, 261.6], [130.8, 196, 261.6, 329.6], [98, 146.8, 196, 246.9]], N = 32 * SR, b = new Float64Array(N), dur = 11;
  CH.forEach((c, i) => c.forEach((f) => [-3, 3].forEach((det) => {
    const hz = f * Math.pow(2, det / 1200);
    for (let j = 0; j < dur * SR; j++) { const t = j / SR, g = 0.05 * Math.min(1, t / 3.5, (dur - t) / 3.5); b[(i * 8 * SR + j) % N] += (2 / Math.PI) * Math.asin(Math.sin(2 * Math.PI * hz * t)) * g; }
  })));
  const k = coefs('lowpass', 620, 0.2);
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  for (let r = 0; r < 2; r++) for (let i = 0; i < N; i++) { const x = b[i]; if (r === 0 && i < N - SR) continue; const y = k[0] * x + k[1] * x1 + k[2] * x2 - k[3] * y1 - k[4] * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; if (r) b[i] = y; }
  list.push('music ' + save('music', b, false).map((v) => v.toFixed(2)).join(' '));
}
console.log(list.length + ' sounds in sounds/\n' + list.join('\n'));
