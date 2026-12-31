// The effects each skill's going to want, made into src/runtime/flipbooks.luau (see flips.luau): a match is played with
// each (tests/books.luau) and what it used written down.      node tools/books.js [skill...]
const { spawn } = require('child_process'), fs = require('fs'), path = require('path');
const luau = process.env.LUAU || 'E:/Anime_Mythoria/.tools/luau/luau.exe';
const file = path.join(__dirname, '..', 'src', 'runtime', 'flipbooks.luau'), keep = path.join(__dirname, 'books.json');
const have = fs.existsSync(keep) ? JSON.parse(fs.readFileSync(keep, 'utf8')) : {};
const all = 'grapple cloak decoy archery murasaki blaze galaxy demon lock shield cards vampire deflect chidori octo steal jumper sande hack fang aurum roar truck guanyin adapt judge excal ea reap'.split(' ');
const todo = process.argv.length > 2 ? process.argv.slice(2) : all;
const one = () => {
  const k = todo.shift();
  if (!k) return Promise.resolve();
  return new Promise((done) => {
    const t0 = Date.now(), p = spawn(luau, ['-O2', '--codegen', path.join(__dirname, '..', 'tests', 'books.luau'), '-a', k]);
    let s = '';
    p.stdout.on('data', (d) => (s += d)); p.stderr.on('data', (d) => (s += d));
    p.on('close', (code) => {
      // (its variants all together: the 4th word's which)
      const l = [...s.matchAll(/^@@BOOK (\S+)/gm)].map((m) => m[1]);
      console.log(k, l.length, ((Date.now() - t0) / 1000).toFixed(1) + ' s', (s.match(/errors: \d+/) ?? ['NO END ' + s.slice(-300)])[0]);
      if (l.length && !code) have[k] = l;
      done(one());
    });
  });
};
Promise.all(Array.from({ length: 6 }, one)).then(() => {
  fs.writeFileSync(keep, JSON.stringify(have));
  const n = {};
  for (const l of Object.values(have)) for (const k of new Set(l)) n[k] = (n[k] ?? 0) + 1;
  const m = Object.keys(have).length, common = Object.keys(n).filter((k) => n[k] >= Math.max(3, m * 0.2)).sort();
  // (not frames: things to have ready)
  const more = { guanyin: ['!guanArms', '!guanBones', '!guanHands'], fang: ['!daggers'] };
  for (const k in more) if (have[k]) have[k] = [...new Set([...have[k], ...more[k]])];
  const q = (l) => '{ ' + l.map((k) => JSON.stringify(k)).join(', ') + ' }';
  fs.writeFileSync(file, ['-- The effects a match is going to want, by skill, to be made before it starts. (Made by tools/books.js.)', 'return {', `\tcommon = ${q(common)},`, '\tskills = {', ...Object.keys(have).sort().map((k) => `\t\t${k} = ${q(have[k].filter((b) => !common.includes(b)))},`), '\t},', '}', ''].join('\n'));
  console.log('common', common.length, 'in all', Object.keys(n).length);
});
