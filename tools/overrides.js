// Functions written by hand in Luau, in place of the original's: { module: { name: 'function(...) ... end' } }
// Each file in tools/luau is one: "arena__light.js/addLight.luau" is addLight in arena/light.js.
const fs = require('fs'), path = require('path');
const dir = path.join(__dirname, 'luau'), out = {};
for (const d of fs.existsSync(dir) ? fs.readdirSync(dir) : []) {
  const m = d.replace(/__/g, '/');
  out[m] = {};
  for (const f of fs.readdirSync(path.join(dir, d))) out[m][f.replace(/\.luau$/, '')] = fs.readFileSync(path.join(dir, d, f), 'utf8').replace(/\r\n/g, '\n');
}
module.exports = out;
