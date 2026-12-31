// Lists the places in ProjectZ where JavaScript's looseness about keys could matter in Luau (see README).
const path = require('path');
const { Transpiler } = require('./transpile.js');
const ts = require('typescript');
const P = require('./patches.js'), O = require('./overrides.js');
const tp = new Transpiler({ root: 'E:/ProjectZ/src', entries: ['arena/main.js'], patch: (m, t) => { t = t.replace(/\r\n/g, '\n'); for (const [mod, f, to, all] of P) if (mod === m) t = typeof f === 'string' ? t.split(f).join(to) : t.replace(f, to); return t; }, skip: new Set(['arena/net.js', 'vendor/photon-realtime.js']), ordered: new Set(), luau: O });
const order = tp.order('arena/main.js');
const say = (k, n) => { const sf = n.getSourceFile(); console.log(k, tp.modOf(sf.fileName) + ':' + (sf.getLineAndCharacterOfPosition(n.getStart()).line + 1), n.parent.getText().slice(0, 110).replace(/\s+/g, ' ')); };
for (const m of order) {
  if (tp.o.skip.has(m)) continue;
  const sf = tp.program.getSourceFile(tp.root + '/' + m);
  const go = (n) => {
    if (ts.isElementAccessExpression(n)) {
      const o = tp.kindOf(n.expression), k = tp.kindOf(n.argumentExpression);
      if (o === 'any' && k === 'number' && process.argv[2] === 'any') say('ANYNUM', n);
      if (o === 'any' && k === 'any' && process.argv[2] === 'any') say('ANYANY', n);
      if (o === 'array' && k === 'string') say('ARRSTR', n);
      if (o === 'object' && k === 'number') say('OBJNUM', n);
    }
    if (ts.isObjectLiteralExpression(n) && n.properties.some((p) => p.name && ((ts.isNumericLiteral(p.name)) || (ts.isStringLiteral(p.name) && /^\d+$/.test(p.name.text))))) say('NUMKEYS', n);
    ts.forEachChild(n, go);
  };
  go(sf);
}
