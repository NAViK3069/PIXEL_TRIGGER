// JavaScript -> Luau, for the way ProjectZ is written (ES modules, classes, closures, canvas).
//
// The TypeScript compiler does the parsing and works out what types it can; where it can't tell
// (most parameters), the Luau that comes out copes with either, the way JavaScript would.
//
// How things come out:
//   function f(a)          function(self, a) - every function takes `self` first (nil for a plain call)
//   [a, b]                 a table with [0], [1] and .length (see runtime/js.luau)
//   { a: 1 }               a plain table (its key order kept where it's going to be gone through)
//   class A                JS.class; `get x()` becomes a method get_x
//   module-level names     fields of the module's own table M, so modules can be split into several
//                          ModuleScripts (Studio doesn't take scripts over 200,000 characters)
//   undefined and null     both nil
const ts = require('typescript');
const path = require('path');
const fs = require('fs');

const K = ts.SyntaxKind;
const LUA_RESERVED = new Set(['and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local', 'nil', 'not', 'or', 'repeat', 'return', 'then', 'true', 'until', 'while']);
const TAKEN = new Set([...LUA_RESERVED, 'continue', 'export', 'type', 'typeof', 'JS', 'G', 'M', 'P', 'R', 'self', 'math', 'string', 'table', 'bit32', 'buffer', 'pcall', 'select', 'next', 'error', 'setmetatable', 'getmetatable', 'tostring', 'tonumber', 'pairs', 'ipairs', 'task', 'coroutine', 'game', 'workspace', 'script', 'shared', 'os', 'print', 'warn', 'require', 'assert', 'rawget', 'rawset', 'unpack', 'utf8', 'debug', 'Enum', 'Vector2', 'Color3', '_G', '_']);
const STRING_METHODS = new Set(['split', 'slice', 'includes', 'indexOf', 'lastIndexOf', 'toUpperCase', 'toLowerCase', 'padStart', 'padEnd', 'charAt', 'charCodeAt', 'codePointAt', 'replace', 'replaceAll', 'trim', 'trimStart', 'trimEnd', 'startsWith', 'endsWith', 'repeat', 'match', 'concat', 'at', 'toString', 'toFixed', 'toLocaleString', 'localeCompare', 'substring', 'test', 'exec']);
const MATH1 = new Set(['floor', 'ceil', 'abs', 'sin', 'cos', 'tan', 'atan', 'asin', 'acos', 'exp', 'log', 'sqrt', 'sign', 'log10']);
const P = { OR: 1, AND: 2, CMP: 3, CAT: 5, ADD: 6, MUL: 7, UN: 8, POW: 9, ATOM: 10 };

function luaStr(s) {
  let o = '"';
  for (const ch of s) {
    const c = ch.codePointAt(0);
    if (ch === '"') o += '\\"'; else if (ch === '\\') o += '\\\\'; else if (ch === '\n') o += '\\n'; else if (ch === '\r') o += '\\r'; else if (ch === '\t') o += '\\t';
    else if (c < 32) o += '\\' + String(c).padStart(3, '0'); else o += ch;
  }
  return o + '"';
}
const isId = (s) => /^[A-Za-z_][A-Za-z0-9_]*$/.test(s) && !LUA_RESERVED.has(s);
const field = (s) => (isId(s) ? '.' + s : `[${luaStr(s)}]`);
const num = (v) => (Object.is(v, -0) ? '0' : v < 0 ? `-${-v}` : String(v));

class Transpiler {
  // opts: { root, entries, skip: Set(module), patch(module, text), luau: { module: { fn: source } }, ordered: Set(module), regex: {} }
  constructor(opts) {
    this.o = opts;
    this.root = path.resolve(opts.root).replace(/\\/g, '/');
    const options = { allowJs: true, checkJs: false, noEmit: true, target: ts.ScriptTarget.ESNext, module: ts.ModuleKind.ESNext, moduleResolution: ts.ModuleResolutionKind.Bundler, lib: ['lib.esnext.d.ts', 'lib.dom.d.ts', 'lib.dom.iterable.d.ts'], strict: false, noImplicitAny: false, maxNodeModuleJsDepth: 0, types: [] };
    const host = ts.createCompilerHost(options);
    // (files of our own, in tools/js: in place of the original's of the same name, or besides them)
    const own = opts.own ? path.resolve(opts.own).replace(/\\/g, '/') : null, there = host.fileExists.bind(host), readAny = host.readFile.bind(host);
    const ours = (f) => { const m = own && this.modOf(f), o = m && `${own}/${m}`; return o && there(o) ? o : null; };
    const read = (f) => readAny(ours(f) ?? f);
    host.fileExists = (f) => !!ours(f) || there(f);
    host.readFile = (f) => { const t = read(f); const m = this.modOf(f); return m && t !== undefined ? opts.patch(m, t) : t; };
    const gsf = host.getSourceFile.bind(host);
    host.getSourceFile = (f, v, e, s) => { const m = this.modOf(f); if (!m) return gsf(f, v, e, s); const t = host.readFile(f); return t === undefined ? undefined : ts.createSourceFile(f, t, v, true, ts.ScriptKind.JS); };
    this.program = ts.createProgram(opts.entries.map((e) => `${this.root}/${e}`), options, host);
    this.checker = this.program.getTypeChecker();
    this.warnings = [];
    this.collect();
  }
  modOf(f) {
    f = path.resolve(f).replace(/\\/g, '/');
    return f.toLowerCase().startsWith(this.root.toLowerCase() + '/') ? f.slice(this.root.length + 1) : null;
  }
  warn(node, msg) {
    const sf = node.getSourceFile(), { line } = sf.getLineAndCharacterOfPosition(node.getStart());
    this.warnings.push(`${this.modOf(sf.fileName)}:${line + 1} ${msg}: ${node.getText().slice(0, 90).replace(/\s+/g, ' ')}`);
  }

  // ---- what's known about the whole program ----
  collect() {
    this.files = this.program.getSourceFiles().filter((f) => this.modOf(f.fileName) && !this.o.skip.has(this.modOf(f.fileName)));
    this.refs = new Map();      // symbol -> identifiers that mean it
    this.writes = new Map();    // symbol -> right-hand sides put in it (null: ++ and the like)
    this.getters = new Set();   // names of class getters
    for (const sf of this.files) {
      const walk = (n) => {
        if (ts.isGetAccessor(n) && ts.isClassLike(n.parent)) this.getters.add(n.name.getText());
        if (ts.isIdentifier(n)) {
          const s = this.sym(n);
          if (s) { if (!this.refs.has(s)) this.refs.set(s, []); this.refs.get(s).push(n); }
        }
        if (ts.isBinaryExpression(n) && n.operatorToken.kind >= K.FirstAssignment && n.operatorToken.kind <= K.LastAssignment) this.noteWrite(n.left, n);
        if ((ts.isPrefixUnaryExpression(n) || ts.isPostfixUnaryExpression(n)) && (n.operator === K.PlusPlusToken || n.operator === K.MinusMinusToken)) this.noteWrite(n.operand, null);
        ts.forEachChild(n, walk);
      };
      walk(sf);
    }
    this.sureCache = new Map();
    this.constCache = new Map();
  }
  noteWrite(target, by) {
    if (ts.isIdentifier(target)) { const s = this.sym(target); if (s) { if (!this.writes.has(s)) this.writes.set(s, []); this.writes.get(s).push(by); } return; }
    if (ts.isArrayLiteralExpression(target)) target.elements.forEach((e) => this.noteWrite(ts.isSpreadElement(e) ? e.expression : e, 'unknown'));
    if (ts.isObjectLiteralExpression(target)) target.properties.forEach((p) => this.noteWrite(ts.isPropertyAssignment(p) ? p.initializer : p.name, 'unknown'));
  }
  sym(id) {
    let s;
    if (id.parent && ts.isShorthandPropertyAssignment(id.parent) && id.parent.name === id) s = this.checker.getShorthandAssignmentValueSymbol(id.parent);
    else s = this.checker.getSymbolAtLocation(id);
    if (s && s.flags & ts.SymbolFlags.Alias) s = this.checker.getAliasedSymbol(s);
    return s;
  }
  decl(s) { return s?.valueDeclaration ?? s?.declarations?.[0]; }
  type(n) { try { return this.checker.getTypeAtLocation(n); } catch { return null; } }
  kindOf(n) {   // 'number' | 'string' | 'boolean' | 'array' | 'object' | 'any'
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    const t = this.type(n);
    return t ? this.kindOfType(t) : 'any';
  }
  kindOfType(t) {
    const F = ts.TypeFlags;
    if (t.flags & (F.Any | F.Unknown | F.Never)) return 'any';
    if (t.flags & F.NumberLike) return 'number';
    if (t.flags & F.StringLike) return 'string';
    if (t.flags & F.BooleanLike) return 'boolean';
    if (t.isUnion()) {
      const ks = new Set(t.types.filter((x) => !(x.flags & (F.Null | F.Undefined | F.Void))).map((x) => this.kindOfType(x)));
      return ks.size === 1 ? [...ks][0] : 'any';
    }
    if (t.flags & (F.Null | F.Undefined | F.Void)) return 'any';
    if (this.checker.isArrayType(t) || this.checker.isTupleType(t)) return 'array';
    if (t.flags & F.Object) { const n = t.symbol?.name; if (/^(Uint|Int|Float)\d+(Clamped)?Array$/.test(n)) return 'array'; return 'object'; }
    return 'any';
  }
  // Is this certainly a number (never undefined)?
  sure(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isNumericLiteral(n)) return true;
    if (ts.isPrefixUnaryExpression(n)) return n.operator === K.MinusToken || n.operator === K.PlusToken || n.operator === K.TildeToken || this.sure(n.operand);
    if (ts.isPostfixUnaryExpression(n)) return this.sure(n.operand);
    if (ts.isBinaryExpression(n)) {
      const op = n.operatorToken.kind;
      if ([K.MinusToken, K.AsteriskToken, K.SlashToken, K.PercentToken, K.AsteriskAsteriskToken, K.BarToken, K.AmpersandToken, K.CaretToken, K.LessThanLessThanToken, K.GreaterThanGreaterThanToken, K.GreaterThanGreaterThanGreaterThanToken].includes(op)) return true;
      if (op === K.PlusToken) return this.sure(n.left) && this.sure(n.right);
      if (op === K.QuestionQuestionToken || op === K.BarBarToken) return this.sure(n.right) && this.kindOf(n.left) === 'number';
      return false;
    }
    if (ts.isConditionalExpression(n)) return this.sure(n.whenTrue) && this.sure(n.whenFalse);
    if (ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression) && n.expression.expression.getText() === 'Math') return true;
    if (ts.isPropertyAccessExpression(n)) return n.expression.getText() === 'Math' || (n.name.text === 'length' && ['array', 'string'].includes(this.kindOf(n.expression)));
    if (ts.isIdentifier(n)) {
      const s = this.sym(n);
      if (!s) return false;
      if (this.sureCache.has(s)) return this.sureCache.get(s);
      this.sureCache.set(s, true);   // (going round in a circle: fine)
      const d = this.decl(s);
      const r = !!d && ts.isVariableDeclaration(d) && ts.isIdentifier(d.name) && !!d.initializer && this.sure(d.initializer)
        && (this.writes.get(s) ?? []).every((w) => w === null || (w !== 'unknown' && ts.isBinaryExpression(w) && (w.operatorToken.kind === K.EqualsToken || w.operatorToken.kind === K.PlusEqualsToken ? this.sure(w.right) : w.operatorToken.kind !== K.QuestionQuestionEqualsToken)));
      this.sureCache.set(s, r);
      return r;
    }
    return false;
  }
  // A module-level constant's number, worked out: used in place of its name.
  constant(n, depth = 0) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (depth > 12) return undefined;
    if (ts.isNumericLiteral(n)) return Number(n.text);
    if (ts.isPrefixUnaryExpression(n) && n.operator === K.MinusToken) { const v = this.constant(n.operand, depth + 1); return v === undefined ? v : -v; }
    if (ts.isPropertyAccessExpression(n) && n.expression.getText() === 'Math' && ['PI', 'SQRT1_2', 'SQRT2', 'E', 'LN2'].includes(n.name.text)) return Math[n.name.text];
    if (ts.isBinaryExpression(n)) {
      const f = { [K.PlusToken]: (a, b) => a + b, [K.MinusToken]: (a, b) => a - b, [K.AsteriskToken]: (a, b) => a * b, [K.SlashToken]: (a, b) => a / b }[n.operatorToken.kind];
      if (!f) return undefined;
      const a = this.constant(n.left, depth + 1), b = a === undefined ? a : this.constant(n.right, depth + 1);
      return b === undefined ? b : f(a, b);
    }
    if (ts.isIdentifier(n)) {
      const s = this.sym(n);
      if (!s) return undefined;
      if (this.constCache.has(s)) return this.constCache.get(s);
      this.constCache.set(s, undefined);
      const d = this.decl(s);
      let v;
      if (d && ts.isVariableDeclaration(d) && ts.isIdentifier(d.name) && d.initializer && d.parent.flags & ts.NodeFlags.Const && this.isTop(d)) v = this.constant(d.initializer, depth + 1);
      this.constCache.set(s, v);
      return v;
    }
    return undefined;
  }
  isTop(d) {   // declared at the top of its module?
    let n = d;
    while (n && !ts.isSourceFile(n)) {
      if (ts.isFunctionLike(n) && n !== d) return false;
      if ((ts.isBlock(n) || ts.isForStatement(n) || ts.isForOfStatement(n) || ts.isForInStatement(n) || ts.isCatchClause(n)) && n !== d) return false;
      if (ts.isParameter(n)) return false;
      n = n.parent;
    }
    return !!n;
  }
  fnOf(n) { n = n.parent; while (n && !ts.isFunctionLike(n) && !ts.isSourceFile(n) && !ts.isPropertyDeclaration(n)) n = n.parent; return n; }

  // ---- modules ----
  order(entry) {
    const seen = new Set(), out = [];
    const visit = (m) => {
      if (seen.has(m)) return;
      seen.add(m);
      if (!this.o.skip.has(m)) {
        const sf = this.program.getSourceFile(`${this.root}/${m}`);
        if (!sf) throw new Error('no module ' + m);
        for (const s of sf.statements) if ((ts.isImportDeclaration(s) || ts.isExportDeclaration(s)) && s.moduleSpecifier) visit(path.posix.normalize(path.posix.join(path.posix.dirname(m), s.moduleSpecifier.text)));
      }
      out.push(m);
    };
    visit(entry);
    return out;
  }
  // -> { hoist: [text], run: [text], uses: Set(module) }; each text a run of whole statements, to be put in chunks
  module(m) {
    this.mod = m;
    this.sf = this.program.getSourceFile(`${this.root}/${m}`);
    this.uses = new Set();
    this.tmp = 0;
    this.scopes = [];
    const hoist = [], run = [];
    const unit = (list, f) => { this.out = []; this.ind = 1; this.tmp = 0; f(); if (this.out.length) list.push(this.out.join('\n')); };
    const over = this.o.luau[m] ?? {};
    const asLua = (name, src) => { this.line(`${this.modRef(m)}${field(name)} = ${src.trim()}`); };
    for (const s of this.sf.statements) {
      if (ts.isImportDeclaration(s) || (ts.isExportDeclaration(s))) continue;
      if (ts.isFunctionDeclaration(s)) {
        unit(hoist, () => { this.comments(s); if (over[s.name.text]) asLua(s.name.text, over[s.name.text]); else this.line(`M${field(s.name.text)} = ${this.func(s)}`); });
      } else if (ts.isClassDeclaration(s)) {
        unit(hoist, () => { this.comments(s); this.classHead(s, `M${field(s.name.text)}`); });
        for (const mem of s.members) if (!ts.isPropertyDeclaration(mem) && !ts.isConstructorDeclaration(mem)) unit(hoist, () => {
          this.comments(mem);
          const nm = `${s.name.text}.${mem.name.getText()}`;
          if (over[nm]) this.line(`M${field(s.name.text)}${this.hasStatic(mem) ? '' : '.prototype'}${field(this.memberName(mem))} = ${over[nm].trim()}`);
          else this.classMember(s, mem, `M${field(s.name.text)}`);
        });
        if (s.members.some((x) => ts.isPropertyDeclaration(x) && this.hasStatic(x))) unit(run, () => { for (const x of s.members) if (ts.isPropertyDeclaration(x) && this.hasStatic(x)) this.line(`M${field(s.name.text)}${field(x.name.getText())} = ${x.initializer ? this.ex(x.initializer) : 'nil'}`); });
      } else if (ts.isVariableStatement(s) && s.declarationList.declarations.length === 1 && ts.isIdentifier(s.declarationList.declarations[0].name) && over[s.declarationList.declarations[0].name.text]) {
        unit(run, () => { this.comments(s); asLua(s.declarationList.declarations[0].name.text, over[s.declarationList.declarations[0].name.text]); });
      } else unit(run, () => this.stmt(s));
    }
    return { hoist, run, uses: this.uses };
  }
  modRef(m) { if (m === this.mod) return 'M'; this.uses.add(m); return 'M_' + m.replace(/\.js$/, '').replace(/[^a-zA-Z0-9]/g, '_'); }

  // ---- writing ----
  line(s) { this.out.push('\t'.repeat(this.ind) + s); }
  sub(f) { const o = this.out; this.out = []; const r = f(); const mine = this.out; this.out = o; return [mine, r]; }
  push(lines) { for (const l of lines) this.out.push(l); }
  temp(v) { const t = `_t${++this.tmp}`; this.line(v === undefined ? `local ${t}` : `local ${t} = ${v}`); return t; }
  comments(n) {
    const txt = this.sf.text, r = ts.getLeadingCommentRanges(txt, n.getFullStart()) ?? [];
    for (const c of r) {
      const t = txt.slice(c.pos, c.end);
      if (c.kind === K.SingleLineCommentTrivia) this.line('--' + t.slice(2)); else for (const l of t.slice(2, -2).split('\n')) this.line('-- ' + l.trim().replace(/^\*\s?/, ''));
    }
  }
  // Statements made while working out f's expression go in a do..end of their own if there were temporaries.
  boxed(f) {
    const was = this.tmp;
    this.ind++;
    const [lines] = this.sub(f);
    this.ind--;
    if (lines.some((l) => /^\s*local _t\d+/.test(l))) { this.line('do'); this.push(lines); this.line('end'); } else this.push(lines.map((l) => l.replace(/^\t/, '')));
    this.tmp = was;
  }

  // ---- names ----
  localName(s, text) {
    text = text.replace(/\$/g, '_S_');
    return TAKEN.has(text) || /^_t\d+$/.test(text) || /^M_/.test(text) ? text + '_' : text;
  }
  name(id) {
    const text = id.text;
    if (text === 'undefined') return 'nil';
    const s = this.sym(id), d = this.decl(s);
    if (!s || !d || !this.modOf(d.getSourceFile().fileName)) {
      if (text === 'NaN') return '(0/0)';
      if (text === 'Infinity') return 'math.huge';
      return 'G' + field(text);
    }
    if (this.isTop(d)) {
      const c = this.constant(id);
      if (c !== undefined && Number.isFinite(c)) return c < 0 ? `(${num(c)})` : num(c);
      return this.modRef(this.modOf(d.getSourceFile().fileName)) + field(s.name === 'default' ? 'default' : s.name);
    }
    return this.localName(s, text);
  }
  stable(e) { return /^(-?[\d.]+(e-?\d+)?|nil|true|false|self|"(?:[^"\\]|\\.)*")$/.test(e); }

  // ---- expressions ----
  // ex(node) -> Luau text; may put statements in this.out first. par: the least precedence that needs no brackets.
  ex(n, par = 0) { const [s, p] = this.e(n); return p < par ? `(${s})` : s; }
  // several in order: if a later one needs statements first, the earlier ones are kept in locals before them
  list(nodes, f = (n) => this.ex(n)) {
    const res = [], marks = [];
    for (const n of nodes) {
      const at = this.out.length;
      const v = f(n);
      if (this.out.length > at) {
        let ins = 0;
        for (let i = 0; i < res.length; i++) if (!this.stable(res[i]) && !/^_t\d+$/.test(res[i]) && !/^function\(/.test(res[i])) {
          if (/unpack\(|^\.\.\.$/.test(res[i])) continue;
          const t = `_t${++this.tmp}`;
          this.out.splice(marks[i] + ins, 0, '\t'.repeat(this.ind) + `local ${t} = ${res[i]}`);
          ins++;
          res[i] = t;
        }
      }
      res.push(v);
      marks.push(this.out.length);
    }
    return res;
  }
  // is it safe (and cheap) to write this twice?
  pure(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isIdentifier(n) || n.kind === K.ThisKeyword) return true;
    if (ts.isPropertyAccessExpression(n)) return !n.questionDotToken && !this.getters.has(n.name.text) && this.pure(n.expression);
    if (ts.isElementAccessExpression(n)) return !n.questionDotToken && this.pure(n.expression) && (ts.isNumericLiteral(n.argumentExpression) || ts.isStringLiteral(n.argumentExpression) || ts.isIdentifier(n.argumentExpression));
    return false;
  }
  isBool(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (n.kind === K.TrueKeyword || n.kind === K.FalseKeyword) return true;
    if (ts.isPrefixUnaryExpression(n) && n.operator === K.ExclamationToken) return true;
    if (ts.isBinaryExpression(n)) {
      const k = n.operatorToken.kind;
      if ([K.EqualsEqualsEqualsToken, K.ExclamationEqualsEqualsToken, K.EqualsEqualsToken, K.ExclamationEqualsToken, K.LessThanToken, K.LessThanEqualsToken, K.GreaterThanToken, K.GreaterThanEqualsToken, K.InKeyword, K.InstanceOfKeyword].includes(k)) return true;
      if (k === K.AmpersandAmpersandToken || k === K.BarBarToken) return this.isBool(n.left) && this.isBool(n.right);
    }
    return false;
  }
  // As a condition: [text, precedence]. What's falsy in JavaScript (0, '', NaN) is made so.
  c(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isPrefixUnaryExpression(n) && n.operator === K.ExclamationToken) { const [s, p] = this.c(n.operand); return [`not ${p < P.UN ? `(${s})` : s}`, P.UN]; }
    if (ts.isBinaryExpression(n) && (n.operatorToken.kind === K.AmpersandAmpersandToken || n.operatorToken.kind === K.BarBarToken)) {
      const and = n.operatorToken.kind === K.AmpersandAmpersandToken, pr = and ? P.AND : P.OR;
      const [a, pa] = this.c(n.left);
      const [pre, [b, pb]] = this.sub(() => { this.ind++; const r = this.c(n.right); this.ind--; return r; });
      if (!pre.length) return [`${pa < pr ? `(${a})` : a} ${and ? 'and' : 'or'} ${pb < pr + (and ? 0 : 0) ? `(${b})` : b}`, pr];
      const t = this.temp(pa < P.UN && !and ? `(${a})` : a);
      this.line(`if ${and ? t : 'not ' + t} then`); this.push(pre); this.ind++; this.line(`${t} = ${b}`); this.ind--; this.line('end');
      return [t, P.ATOM];
    }
    if (this.isBool(n)) return this.e(n);
    const k = this.kindOf(n);
    const [s, p] = this.e(n);
    if (k === 'boolean' || k === 'object' || k === 'array') return [s, p];
    if (/^(true|false|nil)$/.test(s)) return [s, p];
    if (k === 'string') return this.pure(n) || /^_t\d+$/.test(s) ? [`${p < P.CMP ? `(${s})` : s} and ${s} ~= ""`, P.AND] : [`JS.truthy(${s})`, P.ATOM];
    if (this.pure(n) || /^_t\d+$/.test(s)) return k === 'number' ? [`${s} and ${s} ~= 0 and ${s} == ${s}`, P.AND] : [`${s} and ${s} ~= 0 and ${s} ~= ""`, P.AND];
    return [`JS.truthy(${s})`, P.ATOM];
  }
  cond(n, par = 0) { const [s, p] = this.c(n); return p < par ? `(${s})` : s; }
  // As a number: undefined counts as NaN, as it would.
  num(n, par = 0) {
    const k = this.kindOf(n);
    const c = this.constant(n);
    if (c !== undefined && Number.isFinite(c) && !ts.isNumericLiteral(n)) return c < 0 && par > 0 ? `(${num(c)})` : num(c);
    if (this.isBool(n) || k === 'boolean' || k === 'string') return `JS.num(${this.ex(n)})`;
    if (this.sure(n)) return this.ex(n, par);
    return `(${this.ex(n, P.OR)} or 0/0)`;
  }
  str(n) {   // as text, for joining
    let m = n;
    while (ts.isParenthesizedExpression(m)) m = m.expression;
    if (ts.isStringLiteralLike(m)) return luaStr(m.text);
    if (ts.isTemplateExpression(m)) return this.ex(m, P.CAT);
    if (ts.isBinaryExpression(m) && m.operatorToken.kind === K.PlusToken && this.kindOf(m) === 'string') return this.ex(m, P.CAT);
    return `JS.str(${this.ex(n)})`;
  }
  e(n) {
    switch (n.kind) {
      case K.ParenthesizedExpression: return this.e(n.expression);
      case K.NumericLiteral: return [num(Number(n.text)), P.ATOM];
      case K.StringLiteral: case K.NoSubstitutionTemplateLiteral: return [luaStr(n.text), P.ATOM];
      case K.TrueKeyword: return ['true', P.ATOM];
      case K.FalseKeyword: return ['false', P.ATOM];
      case K.NullKeyword: return [this.o.nulls?.has(this.mod) ? 'JS.null' : 'nil', P.ATOM];
      case K.ThisKeyword: return ['self', P.ATOM];
      case K.Identifier: return [this.name(n), P.ATOM];
      case K.TemplateExpression: {
        const parts = [];
        const vals = this.list(n.templateSpans.map((s) => s.expression), (x) => this.str(x));
        if (n.head.text) parts.push(luaStr(n.head.text));
        n.templateSpans.forEach((s, i) => { parts.push(vals[i]); if (s.literal.text) parts.push(luaStr(s.literal.text)); });
        return parts.length === 1 ? [parts[0], P.ATOM] : [parts.join(' .. '), P.CAT];
      }
      case K.ArrowFunction: case K.FunctionExpression: return [this.func(n), P.ATOM];
      case K.ArrayLiteralExpression: return this.arrayLit(n);
      case K.ObjectLiteralExpression: return this.objectLit(n);
      case K.PropertyAccessExpression: case K.ElementAccessExpression: case K.CallExpression: return this.chain(n);
      case K.NewExpression: return this.newEx(n);
      case K.ConditionalExpression: return this.ternary(n);
      case K.PrefixUnaryExpression: return this.prefix(n);
      case K.PostfixUnaryExpression: return this.incdec(n, false);
      case K.BinaryExpression: return this.binary(n);
      case K.TypeOfExpression: return [`JS.typeof(${this.ex(n.expression)})`, P.ATOM];
      case K.VoidExpression: this.effect(n.expression); return ['nil', P.ATOM];
      case K.DeleteExpression: this.effect(n); return ['true', P.ATOM];
      case K.AwaitExpression: return [`JS.await(${this.ex(n.expression)})`, P.ATOM];
      case K.RegularExpressionLiteral: return [`JS.regex(${luaStr(n.text)})`, P.ATOM];
      case K.ClassExpression: { const t = this.temp(); this.classHead(n, t); for (const m of n.members) if (!ts.isPropertyDeclaration(m) && !ts.isConstructorDeclaration(m)) this.classMember(n, m, t); return [t, P.ATOM]; }
      default: throw this.fail(n, 'expression ' + K[n.kind]);
    }
  }
  fail(n, why) { const { line } = n.getSourceFile().getLineAndCharacterOfPosition(n.getStart()); return new Error(`${this.mod}:${line + 1}: ${why}: ${n.getText().slice(0, 120)}`); }

  arrayLit(n) {
    if (!n.elements.length) return ['JS.arr({length = 0})', P.ATOM];
    if (n.elements.some(ts.isSpreadElement)) {
      // runs of plain items between the spread ones
      const parts = this.list(n.elements, (x) => (ts.isSpreadElement(x) ? 'S' + this.ex(x.expression) : 'I' + this.ex(x)));
      const out = []; let run = [];
      const flush = () => { if (run.length) { out.push(this.arrText(run)); run = []; } };
      n.elements.forEach((x, i) => { const v = /^_t/.test(parts[i]) ? parts[i] : parts[i].slice(1); if (ts.isSpreadElement(x)) { flush(); out.push(v); } else run.push(v); });
      flush();
      return [`JS.concat(${out.join(', ')})`, P.ATOM];
    }
    return [this.arrText(this.list(n.elements, (x) => (ts.isOmittedExpression(x) ? 'nil' : this.ex(x)))), P.ATOM];
  }
  arrText(v) {
    v = v.map((x, i) => (i === v.length - 1 && /\)$/.test(x) ? `(${x})` : x));
    return `JS.arr({[0] = ${v[0].replace(/^\((.*)\)$/s, (a, b) => (v.length === 1 ? b : a))}${v.length > 1 ? ', ' + v.slice(1).join(', ') : ''}, length = ${v.length}})`;
  }
  keyText(name) {
    if (ts.isIdentifier(name) || ts.isStringLiteral(name)) return isId(name.text) ? name.text : `[${luaStr(name.text)}]`;   // ('0' stays a string: it's looked up by letter)
    if (ts.isNumericLiteral(name)) return `[${num(Number(name.text))}]`;
    if (ts.isComputedPropertyName(name)) return `[${this.ex(name.expression)}]`;
    throw this.fail(name, 'key');
  }
  // Is an object's key order going to matter? (Tables made as a module loads, and everything in the modules that say so.)
  keepsOrder(n) {
    if (this.o.ordered.has(this.mod)) return true;
    const p = n.parent;
    if (ts.isCallExpression(p) && /^Object\.(entries|keys|values)$/.test(p.expression.getText())) return true;
    let x = n;
    while (x && !ts.isSourceFile(x)) { if (ts.isFunctionLike(x)) return false; x = x.parent; }
    return true;
  }
  objectLit(n) {
    if (!n.properties.length) return ['{}', P.ATOM];
    const spread = n.properties.some(ts.isSpreadAssignment);
    const acc = n.properties.filter((p) => ts.isGetAccessor(p) || ts.isSetAccessor(p));
    const items = this.list(n.properties.filter((p) => !acc.includes(p)), (p) => {
      if (ts.isSpreadAssignment(p)) return this.ex(p.expression);
      if (ts.isShorthandPropertyAssignment(p)) return this.name(p.name);
      if (ts.isMethodDeclaration(p)) return this.func(p);
      return this.ex(p.initializer);
    });
    const plain = n.properties.filter((p) => !acc.includes(p));
    let text;
    const order = this.keepsOrder(n);
    const table = (ps, vs) => {
      const multi = ps.length > 6 || vs.some((v) => v.includes('\n'));
      const inner = ps.map((p, i) => `${this.keyText(p.name)} = ${vs[i]}`);
      const pad = '\t'.repeat(this.ind + 1);
      const t = multi ? `{\n${inner.map((x) => pad + x + ',').join('\n')}\n${'\t'.repeat(this.ind)}}` : `{${inner.join(', ')}}`;
      if (!order || ps.length < 2 || ps.some((p) => ts.isComputedPropertyName(p.name))) return t;
      return `JS.ordered(${t}, {${ps.map((p) => (ts.isNumericLiteral(p.name) ? p.name.text : luaStr(p.name.text))).join(', ')}})`;
    };
    if (spread) {
      const args = []; let ps = [], vs = [];
      const flush = () => { if (ps.length) { args.push(table(ps, vs)); ps = []; vs = []; } };
      plain.forEach((p, i) => { if (ts.isSpreadAssignment(p)) { flush(); args.push(items[i]); } else { ps.push(p); vs.push(items[i]); } });
      flush();
      text = `JS.assign(${order ? 'JS.ordered({}, {})' : '{}'}, ${args.join(', ')})`;
    } else text = plain.length ? table(plain, items) : '{}';
    if (acc.length) {
      const g = acc.filter(ts.isGetAccessor).map((p) => `${this.keyText(p.name)} = ${this.func(p)}`), s = acc.filter(ts.isSetAccessor).map((p) => `${this.keyText(p.name)} = ${this.func(p)}`);
      text = `JS.accessors(${text}, {${g.join(', ')}}, {${s.join(', ')}})`;
    }
    return [text, P.ATOM];
  }
  newEx(n) {
    const args = this.args(n.arguments ?? []);
    const c = this.ex(n.expression, P.ATOM);
    return [`${c}.new(${args.join(', ')})`, P.ATOM];
  }
  args(nodes) {
    const at = nodes.findIndex(ts.isSpreadElement);
    if (at >= 0 && at < nodes.length - 1) {
      const parts = this.list(nodes, (x) => this.ex(ts.isSpreadElement(x) ? x.expression : x)), out = []; let run = [];
      nodes.forEach((x, i) => { if (ts.isSpreadElement(x)) { if (run.length) out.push(this.arrText(run)); run = []; out.push(parts[i]); } else run.push(parts[i]); });
      if (run.length) out.push(this.arrText(run));
      return [`JS.unpack(JS.concat(${out.join(', ')}))`];
    }
    return this.list(nodes, (x) => (ts.isSpreadElement(x) ? `JS.unpack(${this.ex(x.expression)})` : this.ex(x)));
  }

  // a.b, a[b], a(b), with ?. anywhere along the way
  chain(n) {
    const links = [];
    let x = n;
    for (;;) {
      if (ts.isPropertyAccessExpression(x) || ts.isElementAccessExpression(x) || ts.isCallExpression(x)) { links.unshift(x); x = x.expression; }
      else if (ts.isNonNullExpression(x)) x = x.expression;
      else break;
    }
    if (!links.some((l) => l.questionDotToken)) return this.access(n);
    // everything up to the first ?. is an ordinary expression; after it, only if that's not nil
    const i = links.findIndex((l) => l.questionDotToken), q = links[i];
    const base = q.expression;
    const later = links.slice(i);
    const go = (baseText, recv) => {   // the rest of the chain, on text
      let cur = [baseText, P.ATOM], self = recv;
      const guards = [];
      later.forEach((l, j) => {
        if (j > 0 && l.questionDotToken) {
          if (/[(:]/.test(cur[0].replace(/\[.*?\]/g, ''))) { const t = this.temp(cur[0]); cur = [t, P.ATOM]; }
          guards.push(cur[0]);
        }
        const prev = cur;
        cur = this.link(l, cur, self, later[j + 1]);
        self = cur.recv ?? prev[0];
      });
      return [cur, guards];
    };
    // a method being called through ?.( : a.b?.(x) needs a
    let recv = null, b;
    if (ts.isCallExpression(q) && (ts.isPropertyAccessExpression(base) || ts.isElementAccessExpression(base)) && !base.questionDotToken) {
      recv = this.pure(base.expression) ? this.ex(base.expression, P.ATOM) : this.temp(this.ex(base.expression));
      b = this.link(base, [recv, P.ATOM], null, null)[0];
      if (!this.pure(base)) b = this.temp(b);
    } else if (this.pure(base)) b = this.ex(base, P.ATOM);
    else b = this.temp(this.ex(base));
    this.ind++;
    const [pre, [[text, p], guards]] = this.sub(() => go(b, recv));
    this.ind--;
    if (!pre.length) return [`${[b, ...guards].join(' and ')} and ${p < P.CMP ? `(${text})` : text}`, P.AND];
    // (statements are needed on the way: do it step by step)
    const t = this.temp();
    this.line(`if ${b} then`);
    this.push(pre);
    this.ind++;
    this.line(guards.length ? `${t} = ${guards.join(' and ')} and ${text}` : `${t} = ${text}`);
    this.ind--;
    this.line('end');
    return [t, P.ATOM];
  }
  // one link of an optional chain, on text
  link(l, [on], recv, next) {
    if (ts.isPropertyAccessExpression(l)) {
      if (next && ts.isCallExpression(next) && !next.questionDotToken) return Object.assign([on, P.ATOM], { recv: on, method: l });
      const r = [this.prop(l, on), P.ATOM]; r.recv = on; return r;
    }
    if (ts.isElementAccessExpression(l)) { const r = [this.elem(l, on, this.ex(l.argumentExpression)), P.ATOM]; r.recv = on; return r; }
    // a call
    const p = l.expression;
    if (!l.questionDotToken && ts.isPropertyAccessExpression(p)) return [this.method(p, on, this.args(l.arguments), l), P.ATOM];
    return [`${on}(${[recv ?? 'nil', ...this.args(l.arguments)].join(', ')})`, P.ATOM];
  }
  access(n) {
    if (ts.isPropertyAccessExpression(n)) {
      const nm = n.name.text;
      if (n.expression.kind === K.SuperKeyword) return [`${this.superOf(n)}.prototype${field(nm)}`, P.ATOM];
      if (n.expression.getText() === 'Math') { const c = this.constant(n); return c !== undefined ? [num(c), P.ATOM] : [`G.Math${field(nm)}`, P.ATOM]; }
      return [this.prop(n, this.ex(n.expression, P.ATOM)), P.ATOM];
    }
    if (ts.isElementAccessExpression(n)) {
      const [o, k] = this.list([n.expression, n.argumentExpression], (x) => (x === n.expression ? this.ex(x, P.ATOM) : this.ex(x)));
      return [this.elem(n, o, k), P.ATOM];
    }
    return this.call(n);
  }
  atom(o) { return /^("|\{|JS\.arr\(|-?\d|function)/.test(o) ? `(${o})` : o; }
  // f.x, f being a function: Luau's functions hold nothing, so it's kept beside them
  onFunction(x) {
    if (!ts.isIdentifier(x)) return false;
    const d = this.decl(this.sym(x));
    return !!d && !!this.modOf(d.getSourceFile().fileName) && (ts.isFunctionDeclaration(d) || (ts.isVariableDeclaration(d) && !!d.initializer && ts.isArrowFunction(d.initializer)));
  }
  prop(n, o) {
    const nm = n.name.text;
    if (this.onFunction(n.expression)) return `JS.statics(${o})${field(nm)}`;
    o = this.atom(o);
    if (nm === 'length') { const k = this.kindOf(n.expression); return k === 'string' ? `#${o}` : k === 'array' ? `${o}.length` : `JS.len(${o})`; }
    if (this.getters.has(nm)) {
      const s = this.checker.getSymbolAtLocation(n.name), ot = this.type(n.expression);
      if (s && s.flags & ts.SymbolFlags.Accessor && ts.isClassLike(this.decl(s).parent)) return `${o}:get_${nm}()`;
      if (!s || !ot || ot.flags & ts.TypeFlags.Any) return `JS.get(${o}, ${luaStr(nm)}, "get_${nm}")`;
    }
    return o + field(nm);
  }
  elem(n, o, k) {
    if (this.kindOf(n.expression) === 'string') return `JS.charAt(${o}, ${k})`;
    return `${this.atom(o)}[${k}]`;
  }
  call(n) {
    const f = n.expression;
    if (f.kind === K.SuperKeyword) return [`${this.superOf(n)}.ctor(${['self', ...this.args(n.arguments)].join(', ')})`, P.ATOM];
    if (ts.isPropertyAccessExpression(f)) {
      const nm = f.name.text;
      if (f.expression.kind === K.SuperKeyword) return [`${this.superOf(n)}.prototype${field(nm)}(${['self', ...this.args(n.arguments)].join(', ')})`, P.ATOM];
      if (f.expression.getText() === 'Math') return this.math(n, nm);
      // what it's called on, then the arguments, in that order
      const nodes = [f.expression, ...n.arguments];
      if (n.arguments.slice(0, -1).some(ts.isSpreadElement)) { const o = this.temp(this.ex(f.expression)); return [this.method(f, o, this.args(n.arguments), n), P.ATOM]; }
      const [o, ...a] = this.list(nodes, (x) => (x === f.expression ? this.ex(x, P.ATOM) : ts.isSpreadElement(x) ? `JS.unpack(${this.ex(x.expression)})` : this.ex(x)));
      return [this.method(f, o, a, n), P.ATOM];
    }
    if (ts.isElementAccessExpression(f)) {
      const [o, k] = this.list([f.expression, f.argumentExpression], (x) => (x === f.expression ? this.ex(x, P.ATOM) : this.ex(x)));
      const t = this.pure(f.expression) || this.stable(o) ? o : this.temp(o);
      return [`${t}[${k}](${[t, ...this.args(n.arguments)].join(', ')})`, P.ATOM];
    }
    const [g, ...a] = this.list([f, ...n.arguments.slice(0, 0)], (x) => this.ex(x, P.ATOM));
    const args = this.args(n.arguments);
    return [`${/^function/.test(g) ? `(${g})` : g}(${['nil', ...args].join(', ')})`, P.ATOM];
  }
  method(p, o, a, n) {
    const nm = p.name.text, k = this.kindOf(p.expression);
    o = this.atom(o);
    if (nm === 'call' || nm === 'apply' || nm === 'bind') return `JS.f${nm}(${[o, ...a].join(', ')})`;
    if (k === 'string' || k === 'number' || (STRING_METHODS.has(nm) && k !== 'array' && !(k === 'object' && this.checker.getSymbolAtLocation(p.name)))) return `JS.S.${nm}${LUA_RESERVED.has(nm) ? '_' : ''}(${[o, ...a].join(', ')})`.replace('JS.S.repeat_(', 'JS.S.rep(');
    if (this.getters.has(nm)) { const s = this.checker.getSymbolAtLocation(p.name); if (s && s.flags & ts.SymbolFlags.Accessor) this.warn(n, 'calling a getter'); }
    if (LUA_RESERVED.has(nm)) { const t = /^[\w.]+$/.test(o) ? o : this.temp(o); return `${t}[${luaStr(nm)}](${[t, ...a].join(', ')})`; }
    return `${o}:${nm}(${a.join(', ')})`;
  }
  math(n, nm) {
    const A = n.arguments;
    if (A.some(ts.isSpreadElement)) return [`G.Math:${nm}(${this.args(A).join(', ')})`, P.ATOM];
    if (nm === 'random') return ['math.random()', P.ATOM];
    const a = this.list(A, (x) => this.num(x, nm === 'round' ? P.ADD : 0));
    if (nm === 'round') return [`math.floor(${a[0]} + 0.5)`, P.ATOM];
    if (nm === 'pow') return [`${/^[\w.]+$/.test(a[0]) ? a[0] : `(${a[0]})`} ^ ${/^[\w.]+$/.test(a[1]) ? a[1] : `(${a[1]})`}`, P.POW];
    if (nm === 'atan2') return [`math.atan2(${a.join(', ')})`, P.ATOM];
    if (nm === 'min' || nm === 'max') return a.length ? [`math.${nm}(${a.join(', ')})`, P.ATOM] : [nm === 'min' ? 'math.huge' : '-math.huge', P.ATOM];
    if (MATH1.has(nm)) return [`math.${nm}(${a.join(', ')})`, P.ATOM];
    return [`JS.${nm}(${a.join(', ')})`, P.ATOM];
  }
  ternary(n) {
    const c = this.cond(n.condition);
    this.ind++;
    const [p1, a] = this.sub(() => this.ex(n.whenTrue)), [p2, b] = this.sub(() => this.ex(n.whenFalse));
    this.ind--;
    if (!p1.length && !p2.length) return [`(if ${c} then ${a} else ${b})`, P.ATOM];
    const t = this.temp();
    this.line(`if ${c} then`); this.push(p1); this.ind++; this.line(`${t} = ${a}`); this.ind--; this.line('else'); this.push(p2); this.ind++; this.line(`${t} = ${b}`); this.ind--; this.line('end');
    return [t, P.ATOM];
  }
  prefix(n) {
    const op = n.operator;
    if (op === K.ExclamationToken) return this.c(n);
    if (op === K.PlusPlusToken || op === K.MinusMinusToken) return this.incdec(n, true);
    if (op === K.MinusToken) { const c = this.constant(n); if (c !== undefined) return [num(c), c < 0 ? P.UN : P.ATOM]; return [`-${this.num(n.operand, P.UN)}`, P.UN]; }
    if (op === K.PlusToken) return this.sure(n.operand) && this.kindOf(n.operand) === 'number' ? this.e(n.operand) : [`JS.num(${this.ex(n.operand)})`, P.ATOM];
    if (op === K.TildeToken) return [`JS.bnot(${this.num(n.operand)})`, P.ATOM];
    throw this.fail(n, 'prefix');
  }
  // the place an assignment goes: { get: text, set(value) }
  target(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isIdentifier(n)) { const t = this.nameForWrite(n); return { get: t, set: (v) => this.line(`${t} = ${v}`), num: this.sure(n) }; }
    if (ts.isPropertyAccessExpression(n)) {
      let o = this.ex(n.expression, P.ATOM);
      if (!this.pure(n.expression)) o = this.temp(o);
      if (n.name.text === 'length') return { get: `${o}.length`, set: (v) => this.line(`JS.setLength(${o}, ${v})`), num: true };
      if (this.onFunction(n.expression)) o = `JS.statics(${o})`;
      const t = o + field(n.name.text);
      return { get: this.getters.has(n.name.text) ? this.prop(n, o) : t, set: (v) => this.line(`${t} = ${v}`) };
    }
    if (ts.isElementAccessExpression(n)) {
      let [o, k] = this.list([n.expression, n.argumentExpression], (x) => (x === n.expression ? this.ex(x, P.ATOM) : this.ex(x)));
      if (!this.pure(n.expression)) o = this.temp(o);
      if (!this.stable(k) && !ts.isIdentifier(n.argumentExpression)) k = this.temp(k);
      const kk = this.kindOf(n.argumentExpression), typed = /^(Uint|Int|Float)\d+/.test(this.type(n.expression)?.symbol?.name ?? '');
      const direct = kk === 'string' || typed;
      return { get: `${o}[${k}]`, set: (v) => this.line(direct ? `${o}[${k}] = ${v}` : `JS.set(${o}, ${k}, ${v})`), typed };
    }
    throw this.fail(n, 'target');
  }
  nameForWrite(id) {
    const s = this.sym(id), d = this.decl(s);
    if (s && d && this.modOf(d.getSourceFile().fileName) && this.isTop(d)) return this.modRef(this.modOf(d.getSourceFile().fileName)) + field(s.name);
    return this.name(id);
  }
  incdec(n, pre) {
    const t = this.target(n.operand), d = n.operator === K.PlusPlusToken ? '+' : '-';
    const cur = t.num ? t.get : `(${t.get} or 0/0)`;
    if (pre) { t.set(`${cur} ${d} 1`); return [this.temp(t.get), P.ATOM]; }
    const was = this.temp(cur);
    t.set(`${was} ${d} 1`);
    return [was, P.ATOM];
  }
  binary(n) {
    const op = n.operatorToken.kind, L = n.left, Rr = n.right;
    if (op >= K.FirstAssignment && op <= K.LastAssignment) return this.assignment(n, true);
    if (op === K.CommaToken) { this.effect(L); return this.e(Rr); }
    if (op === K.AmpersandAmpersandToken || op === K.BarBarToken || op === K.QuestionQuestionToken) return this.logical(n);
    if (op === K.InKeyword) { const [a, b] = this.list([L, Rr]); return [`JS.has(${b}, ${a})`, P.ATOM]; }
    if (op === K.InstanceOfKeyword) { const [a, b] = this.list([L, Rr]); return [`JS.instanceof(${a}, ${b})`, P.ATOM]; }
    const eq = { [K.EqualsEqualsEqualsToken]: '==', [K.EqualsEqualsToken]: '==', [K.ExclamationEqualsEqualsToken]: '~=', [K.ExclamationEqualsToken]: '~=' }[op];
    if (eq) { const [a, b] = this.list([L, Rr], (x) => this.ex(x, P.CAT)); return [`${a} ${eq} ${b}`, P.CMP]; }
    const c = this.constant(n);
    if (c !== undefined && Number.isFinite(c)) return [num(c), c < 0 ? P.UN : P.ATOM];
    return this.arith(op, L, Rr, () => this.list([L, Rr], (x) => this.operand(op, x, x === L)), n);
  }
  operand(op, x, left) {
    const pr = this.prec(op);
    if (op === K.PlusToken && this.plusKind === 'cat') return this.str(x);
    if ([K.LessThanToken, K.LessThanEqualsToken, K.GreaterThanToken, K.GreaterThanEqualsToken].includes(op) && this.kindOf(x) === 'string') return this.ex(x, P.CAT);
    return this.num(x, left ? pr : pr + 1);
  }
  prec(op) { return { [K.PlusToken]: P.ADD, [K.MinusToken]: P.ADD, [K.AsteriskToken]: P.MUL, [K.SlashToken]: P.MUL, [K.AsteriskAsteriskToken]: P.POW, [K.LessThanToken]: P.CMP, [K.LessThanEqualsToken]: P.CMP, [K.GreaterThanToken]: P.CMP, [K.GreaterThanEqualsToken]: P.CMP }[op] ?? 0; }
  plus(a, b) {
    const ka = this.kindOf(a), kb = this.kindOf(b);
    if (ka === 'string' || kb === 'string') return 'cat';
    if (ka === 'any' && kb === 'any') return 'dyn';
    return 'num';
  }
  arith(op, L, Rr, get, n) {
    if (op === K.PlusToken) {
      const k = this.plus(L, Rr), was = this.plusKind;
      if (k === 'dyn' && !this.sure(L) && !this.sure(Rr)) { this.warn(n, 'either sum'); const [a, b] = this.list([L, Rr]); return [`JS.add(${a}, ${b})`, P.ATOM]; }
      this.plusKind = k === 'cat' ? 'cat' : null;
      const kind = this.plusKind;
      const [a, b] = this.list([L, Rr], (x) => { this.plusKind = null; return kind === 'cat' ? this.str(x) : this.num(x, x === L ? P.ADD : P.ADD + 1); });
      this.plusKind = was;
      return kind === 'cat' ? [`${a} .. ${b}`, P.CAT] : [`${a} + ${b}`, P.ADD];
    }
    const [a, b] = get();
    return this.arithText(op, a, b, L, Rr);
  }
  arithText(op, a, b, L, Rr) {
    const simple = { [K.MinusToken]: '-', [K.AsteriskToken]: '*', [K.SlashToken]: '/', [K.LessThanToken]: '<', [K.LessThanEqualsToken]: '<=', [K.GreaterThanToken]: '>', [K.GreaterThanEqualsToken]: '>=', [K.AsteriskAsteriskToken]: '^' }[op];
    if (simple) return [`${a} ${simple} ${b}`, this.prec(op)];
    if (op === K.PercentToken) return [`math.fmod(${a}, ${b})`, P.ATOM];
    const lit = (x) => /^\d+$/.test(x) && Number(x) < 2147483648;
    if (op === K.BarToken && b === '0') return [`JS.int(${a})`, P.ATOM];
    if (op === K.AmpersandToken && (lit(a) || lit(b))) return [`JS.band(${a}, ${b})`, P.ATOM];
    const f = { [K.AmpersandToken]: 'band', [K.BarToken]: 'bor', [K.CaretToken]: 'bxor', [K.LessThanLessThanToken]: 'shl', [K.GreaterThanGreaterThanToken]: 'sar', [K.GreaterThanGreaterThanGreaterThanToken]: 'shr' }[op];
    if (f) return [`JS.${f}(${a}, ${b})`, P.ATOM];
    throw this.fail(L, 'operator ' + K[op]);
  }
  logical(n) {
    const op = n.operatorToken.kind, L = n.left, Rr = n.right;
    if (op !== K.QuestionQuestionToken && this.isBool(L) && (op === K.AmpersandAmpersandToken || this.isBool(Rr))) {
      const and = op === K.AmpersandAmpersandToken, pr = and ? P.AND : P.OR;
      const a = this.cond(L, pr);
      const [pre, b] = this.sub(() => { this.ind++; const r = this.ex(Rr, pr); this.ind--; return r; });
      if (!pre.length) return [`${a} ${and ? 'and' : 'or'} ${b}`, pr];
      const t = this.temp(a);
      this.line(`if ${and ? t : 'not ' + t} then`); this.push(pre); this.ind++; this.line(`${t} = ${b}`); this.ind--; this.line('end');
      return [t, P.ATOM];
    }
    const a0 = this.ex(L);
    const again = this.pure(L) || /^_t\d+$/.test(a0);
    const [pre, b] = this.sub(() => { this.ind++; const r = this.ex(Rr); this.ind--; return r; });
    if (op === K.QuestionQuestionToken) {
      const k = this.kindOf(L);
      if (!pre.length && (k === 'number' || k === 'string' || k === 'object' || k === 'array')) return [`${this.ex2(a0, L)} or ${/ or | and /.test(b) ? `(${b})` : b}`, P.OR];
      if (!pre.length && again) return [`(if ${a0} ~= nil then ${a0} else ${b})`, P.ATOM];
      const t = again && !this.stable(a0) && /^_t/.test(a0) ? a0 : this.temp(a0);
      if (!pre.length) return [`(if ${t} ~= nil then ${t} else ${b})`, P.ATOM];
      this.line(`if ${t} == nil then`); this.push(pre); this.ind++; this.line(`${t} = ${b}`); this.ind--; this.line('end');
      return [t, P.ATOM];
    }
    const and = op === K.AmpersandAmpersandToken, k = this.kindOf(L), easy = k === 'object' || k === 'array' || k === 'boolean';
    if (!pre.length && easy) { const pr = and ? P.AND : P.OR; const bb = / or | and |^not /.test(b) ? `(${b})` : b, aa = / or | and /.test(a0) ? `(${a0})` : a0; return [`${aa} ${and ? 'and' : 'or'} ${bb}`, pr]; }
    const t = again ? (/[ ]/.test(a0) ? this.temp(a0) : a0) : this.temp(a0);
    const test = easy ? t : k === 'number' ? `${t} and ${t} ~= 0 and ${t} == ${t}` : `${t} and ${t} ~= 0 and ${t} ~= "" and ${t} == ${t}`;
    if (!pre.length) return [and ? `(if ${test} then ${b} else ${t})` : `(if ${test} then ${t} else ${b})`, P.ATOM];
    const v = this.temp(t);
    this.line(and ? `if ${test} then` : `if not (${test}) then`); this.push(pre); this.ind++; this.line(`${v} = ${b}`); this.ind--; this.line('end');
    return [v, P.ATOM];
  }
  ex2(a) { return / or | and |^not /.test(a) ? `(${a})` : a; }

  // ---- assignment ----
  assignment(n, want) {
    const op = n.operatorToken.kind, L = n.left, Rr = n.right;
    if (op === K.EqualsToken) {
      if (ts.isArrayLiteralExpression(L) || ts.isObjectLiteralExpression(L)) {
        const v = this.temp(this.ex(Rr));
        this.unpackTo(L, v);
        return [v, P.ATOM];
      }
      const t = this.target(L);
      let v = this.ex(Rr);
      if (want && !this.stable(v)) v = this.temp(v);
      t.set(v);
      return [v, P.ATOM];
    }
    const t = this.target(L);
    const lg = { [K.QuestionQuestionEqualsToken]: 'n', [K.BarBarEqualsToken]: 'o', [K.AmpersandAmpersandEqualsToken]: 'a' }[op];
    if (lg) {
      const g = t.get;
      this.line(lg === 'n' ? `if ${g} == nil then` : lg === 'o' ? `if not JS.truthy(${g}) then` : `if JS.truthy(${g}) then`);
      this.ind++; t.set(this.ex(Rr)); this.ind--; this.line('end');
      return [want ? this.temp(g) : g, P.ATOM];
    }
    const bop = { [K.PlusEqualsToken]: K.PlusToken, [K.MinusEqualsToken]: K.MinusToken, [K.AsteriskEqualsToken]: K.AsteriskToken, [K.SlashEqualsToken]: K.SlashToken, [K.PercentEqualsToken]: K.PercentToken, [K.BarEqualsToken]: K.BarToken, [K.AmpersandEqualsToken]: K.AmpersandToken, [K.CaretEqualsToken]: K.CaretToken, [K.LessThanLessThanEqualsToken]: K.LessThanLessThanToken, [K.GreaterThanGreaterThanEqualsToken]: K.GreaterThanGreaterThanToken, [K.GreaterThanGreaterThanGreaterThanEqualsToken]: K.GreaterThanGreaterThanGreaterThanToken, [K.AsteriskAsteriskEqualsToken]: K.AsteriskAsteriskToken }[op];
    if (!bop) throw this.fail(n, 'assignment');
    let v;
    if (bop === K.PlusToken && this.plus(L, Rr) === 'cat') v = `JS.str(${t.get}) .. ${this.str(Rr)}`;
    else if (bop === K.PlusToken && this.plus(L, Rr) === 'dyn' && !this.sure(Rr)) { this.warn(n, 'either sum'); v = `JS.add(${t.get}, ${this.ex(Rr)})`; }
    else {
      const cur = t.num ? t.get : `(${t.get} or 0/0)`;
      const r = this.num(Rr, this.prec(bop) + 1);
      v = bop === K.PlusToken ? `${cur} + ${r}` : this.arithText(bop, cur, r, L, Rr)[0];
    }
    t.set(v);
    return [want ? this.temp(t.get) : t.get, P.ATOM];
  }
  unpackTo(pat, v) {   // [a, b.c] = v;  ({ a, b: c } = v)
    if (ts.isArrayLiteralExpression(pat)) {
      // (read all of them first: it might be a swap - but the array's been made by now, so it's safe)
      pat.elements.forEach((e, i) => {
        if (ts.isOmittedExpression(e)) return;
        if (ts.isSpreadElement(e)) return this.target(e.expression).set(`JS.S.slice(${v}, ${i})`);
        this.unpackOne(e, `${v}[${i}]`);
      });
    } else for (const p of pat.properties) {
      if (ts.isShorthandPropertyAssignment(p)) this.unpackOne(p.objectAssignmentInitializer ? { name: p.name, init: p.objectAssignmentInitializer } : p.name, v + field(p.name.text));
      else this.unpackOne(p.initializer, `${v}${ts.isComputedPropertyName(p.name) ? `[${this.ex(p.name.expression)}]` : field(p.name.text)}`);
    }
  }
  unpackOne(e, v) {
    let init = null;
    if (e.init) { init = e.init; e = e.name; }
    else if (ts.isBinaryExpression(e) && e.operatorToken.kind === K.EqualsToken) { init = e.right; e = e.left; }
    if (init) { const t = this.temp(v); this.line(`if ${t} == nil then`); this.ind++; this.line(`${t} = ${this.ex(init)}`); this.ind--; this.line('end'); v = t; }
    if (ts.isArrayLiteralExpression(e) || ts.isObjectLiteralExpression(e)) return this.unpackTo(e, this.temp(v));
    this.target(e).set(v);
  }

  // An expression for what it does, not its value.
  effect(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isBinaryExpression(n)) {
      const op = n.operatorToken.kind;
      if (op >= K.FirstAssignment && op <= K.LastAssignment) return void this.assignment(n, false);
      if (op === K.CommaToken) { this.effect(n.left); this.effect(n.right); return; }
      if (op === K.AmpersandAmpersandToken || op === K.BarBarToken) {
        const c = this.cond(n.left, op === K.BarBarToken ? P.UN : 0);
        this.line(`if ${op === K.BarBarToken ? 'not ' : ''}${c} then`); this.ind++; this.effect(n.right); this.ind--; this.line('end');
        return;
      }
    }
    if (ts.isConditionalExpression(n)) {
      this.line(`if ${this.cond(n.condition)} then`); this.ind++; this.effect(n.whenTrue); this.ind--; this.line('else'); this.ind++; this.effect(n.whenFalse); this.ind--; this.line('end');
      return;
    }
    if (ts.isPrefixUnaryExpression(n) || ts.isPostfixUnaryExpression(n)) {
      if (n.operator === K.PlusPlusToken || n.operator === K.MinusMinusToken) { const t = this.target(n.operand); t.set(`${t.num ? t.get : `(${t.get} or 0/0)`} ${n.operator === K.PlusPlusToken ? '+' : '-'} 1`); return; }
      if (n.operator === K.ExclamationToken) return this.effect(n.operand);
    }
    if (ts.isDeleteExpression(n)) {
      const x = n.expression;
      if (ts.isPropertyAccessExpression(x)) this.line(`${this.ex(x.expression, P.ATOM)}${field(x.name.text)} = nil`);
      else { const [o, k] = this.list([x.expression, x.argumentExpression], (y) => (y === x.expression ? this.ex(y, P.ATOM) : this.ex(y))); this.line(`${o}[${k}] = nil`); }
      return;
    }
    if (ts.isVoidExpression(n)) return this.effect(n.expression);
    const [s] = this.e(n);
    if (/^(nil|true|false|self|_t\d+|[\w.]+)$/.test(s)) return;
    if (ts.isCallExpression(n) || ts.isNewExpression(n)) {
      if (n.kind === K.CallExpression && / and /.test(s) && this.hasOpt(n)) {   // a?.b(c)
        const i = this.splitGuard(s);
        if (i) { this.line(`if ${i[0]} then`); this.ind++; this.line(this.callLine(i[1])); this.ind--; this.line('end'); return; }
        this.line(`local _ = ${s}`); return;
      }
      return this.line(this.callLine(s));
    }
    this.line(`local _ = ${s}`);
  }
  callLine(s) { return /^\(/.test(s) ? ';' + s : s; }
  hasOpt(n) { let x = n; while (x) { if (x.questionDotToken) return true; x = ts.isPropertyAccessExpression(x) || ts.isElementAccessExpression(x) || ts.isCallExpression(x) ? x.expression : null; } return false; }
  splitGuard(s) {   // the last ' and ' that's not inside brackets or quotes
    let d = 0, q = false, last = -1;
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      if (q) { if (ch === '\\') i++; else if (ch === '"') q = false; continue; }
      if (ch === '"') q = true; else if ('([{'.includes(ch)) d++; else if (')]}'.includes(ch)) d--;
      else if (!d && s.startsWith(' and ', i)) last = i;
      else if (!d && s.startsWith('function(', i)) return last > 0 ? [s.slice(0, last), s.slice(last + 5)] : null;
    }
    return last > 0 ? [s.slice(0, last), s.slice(last + 5)] : null;
  }

  // ---- functions and classes ----
  func(n) {
    const arrow = ts.isArrowFunction(n), isAsync = !!n.modifiers?.some((m) => m.kind === K.AsyncKeyword);
    const saved = { out: this.out, ind: this.ind, tmp: this.tmp, fnTry: this.fnTry, loop: this.loop };
    this.out = []; this.ind++; this.tmp = 0; this.fnTry = null; this.loop = null;
    const ps = [arrow ? '_' : 'self'];
    let after = [];
    for (const p of n.parameters) {
      if (p.dotDotDotToken) { ps.push('...'); const nm = this.localName(null, p.name.text); this.line(`local ${nm} = JS.pack(...)`); continue; }
      if (ts.isIdentifier(p.name)) {
        const nm = this.localName(null, p.name.text);
        ps.push(nm);
        if (p.initializer) after.push(() => { this.line(`if ${nm} == nil then`); this.ind++; const v = this.ex(p.initializer); this.line(`${nm} = ${v}`); this.ind--; this.line('end'); });
      } else {
        const nm = `_p${ps.length}`;
        ps.push(nm);
        after.push(() => {
          if (p.initializer) { this.line(`if ${nm} == nil then`); this.ind++; this.line(`${nm} = ${this.ex(p.initializer)}`); this.ind--; this.line('end'); }
          this.bind(p.name, nm);
        });
      }
    }
    for (const f of after) f();
    if (ts.isConstructorDeclaration(n) || n.ctorFields) this.fields(n.ctorFields ?? n.parent, n);
    if (isAsync) { this.line('return JS.async(function()'); this.ind++; }
    if (n.body && ts.isBlock(n.body)) this.block(n.body.statements);
    else if (n.body) this.returnEx(n.body);
    if (isAsync) { this.ind--; this.line('end)'); }
    const body = this.out;
    Object.assign(this, saved);
    const params = arrow && !/\b_\b/.test(ps.slice(1).join()) ? ps : ps;
    if (body.length === 1 && body[0].length < 140 && !body[0].includes('\n') && !/^\s*--/.test(body[0])) return `function(${params.join(', ')}) ${body[0].trim()} end`;
    return `function(${params.join(', ')})\n${body.join('\n')}${body.length ? '\n' : ''}${'\t'.repeat(this.ind)}end`;
  }
  hasStatic(m) { return !!m.modifiers?.some((x) => x.kind === K.StaticKeyword); }
  memberName(m) { const nm = m.name.text ?? m.name.getText(); return ts.isGetAccessor(m) ? 'get_' + nm : ts.isSetAccessor(m) ? 'set_' + nm : nm; }
  superOf(n) { let c = n; while (!ts.isClassLike(c)) c = c.parent; return this.ex(c.heritageClauses[0].types[0].expression, P.ATOM); }
  fields(cls, ctor) {
    // (a class that extends another: after super(...), which is its constructor's first line)
    for (const m of cls.members) if (ts.isPropertyDeclaration(m) && !this.hasStatic(m)) this.line(`self${field(m.name.getText())} = ${m.initializer ? this.ex(m.initializer) : 'nil'}`);
  }
  classHead(n, ref) {
    const ext = n.heritageClauses?.[0]?.types?.[0]?.expression;
    this.line(`${ref} = JS.class(${luaStr(n.name?.text ?? 'class')}${ext ? ', ' + this.ex(ext) : ''})`);
    const ctor = n.members.find((m) => ts.isConstructorDeclaration(m));
    if (ctor) this.line(`${ref}.ctor = ${this.func(ctor)}`);
    else if (n.members.some((m) => ts.isPropertyDeclaration(m) && !this.hasStatic(m))) {
      this.line(`${ref}.ctor = function(self, ...)`); this.ind++;
      if (ext) this.line(`${this.ex(ext)}.ctor(self, ...)`);
      this.fields(n); this.ind--; this.line('end');
    }
  }
  classMember(cls, m, ref) {
    if (ts.isSemicolonClassElement(m)) return;
    this.line(`${ref}${this.hasStatic(m) ? '' : '.prototype'}${field(this.memberName(m))} = ${this.func(m)}`);
  }

  // ---- patterns in declarations and parameters ----
  bind(pat, v, declared) {   // makes locals out of { a, b: [c] = d }
    const put = (name, text) => { const nm = this.localName(null, name.text); this.line(declared?.(name) ? `${this.declRef(name)} = ${text}` : `local ${nm} = ${text}`); };
    const one = (el, text) => {
      if (el.initializer) {
        if (ts.isIdentifier(el.name) && !declared?.(el.name)) {
          const nm = this.localName(null, el.name.text);
          this.line(`local ${nm} = ${text}`);
          this.line(`if ${nm} == nil then`); this.ind++; this.line(`${nm} = ${this.ex(el.initializer)}`); this.ind--; this.line('end');
          return;
        }
        const t = this.temp(text);
        this.line(`if ${t} == nil then`); this.ind++; this.line(`${t} = ${this.ex(el.initializer)}`); this.ind--; this.line('end');
        text = t;
      }
      if (ts.isIdentifier(el.name)) put(el.name, text); else this.bind(el.name, this.temp(text), declared);
    };
    if (ts.isArrayBindingPattern(pat)) {
      const plain = pat.elements.every((e) => ts.isBindingElement(e) && !e.dotDotDotToken && !e.initializer && ts.isIdentifier(e.name)) && !declared;
      if (plain) { this.line(`local ${pat.elements.map((e) => this.localName(null, e.name.text)).join(', ')} = ${pat.elements.map((_, i) => `${v}[${i}]`).join(', ')}`); return; }
      pat.elements.forEach((e, i) => { if (ts.isOmittedExpression(e)) return; if (e.dotDotDotToken) return put(e.name, `JS.S.slice(${v}, ${i})`); one(e, `${v}[${i}]`); });
    } else {
      const used = [];
      for (const e of pat.elements) {
        if (e.dotDotDotToken) { put(e.name, `JS.omit(${v}, {${used.map(luaStr).join(', ')}})`); continue; }
        const key = e.propertyName ?? e.name;
        used.push(key.text);
        const kt = ts.isComputedPropertyName(key) ? `[${this.ex(key.expression)}]` : field(key.text);
        one(e, this.getters.has(key.text) ? `JS.get(${v}, ${luaStr(key.text)}, "get_${key.text}")` : v + kt);
      }
    }
  }
  declRef(name) { const s = this.sym(name), d = this.decl(s); return this.isTop(d) ? `M${field(name.text)}` : this.localName(null, name.text); }

  // ---- statements ----
  // Names used by a function that's written before they are: declared at the top of the block.
  block(stmts) {
    const early = new Set(), fns = [];
    const declares = [];
    for (const s of stmts) {
      if (ts.isFunctionDeclaration(s)) { fns.push(s); continue; }
      if (ts.isVariableStatement(s)) for (const d of s.declarationList.declarations) { const names = (p) => (ts.isIdentifier(p) ? declares.push([p, d]) : p.elements.forEach((e) => { if (!ts.isOmittedExpression(e)) names(e.name); })); names(d.name); }
      if (ts.isClassDeclaration(s)) declares.push([s.name, s]);
    }
    for (const [id, d] of declares) {
      const s = this.sym(id), home = this.fnOf(d);
      for (const r of this.refs.get(s) ?? []) {
        if (this.fnOf(r) === home) continue;
        const inFn = fns.some((f) => r.pos >= f.pos && r.end <= f.end);
        if (r.pos < d.end && r !== id || inFn) { early.add(s); break; }
      }
    }
    if (early.size || fns.length) this.line(`local ${[...[...early].map((s) => this.localName(s, s.name)), ...fns.map((f) => this.localName(null, f.name.text))].join(', ')}`);
    const was = this.early;
    this.early = new Set([...(was ?? []), ...early]);
    for (const f of fns) { this.comments(f); this.line(`${this.localName(null, f.name.text)} = ${this.func(f)}`); }
    let dead = false;
    for (const s of stmts) { if (ts.isFunctionDeclaration(s) || dead) continue; this.stmt(s); if (this.ends(s)) dead = true; }
    this.early = was;
  }
  ends(s) { return ts.isReturnStatement(s) || ts.isBreakStatement(s) || ts.isContinueStatement(s) || ts.isThrowStatement(s); }
  body(s) { if (ts.isBlock(s)) this.block(s.statements); else this.block([s]); }
  returnEx(n) {
    const before = this.out.length;
    const v = n ? this.ex(n) : null;
    void before;
    this.ret(v);
  }
  ret(v) { if (this.fnTry) this.line(`return 1${v ? `, ${v}` : ''}`); else this.line(v ? `return ${v}` : 'return'); }
  stmt(s) {
    this.comments(s);
    switch (s.kind) {
      case K.VariableStatement: return this.vars(s.declarationList);
      case K.ExpressionStatement: return this.boxed(() => this.effect(s.expression));
      case K.EmptyStatement: return;
      case K.ReturnStatement: return this.returnEx(s.expression);   // (what's after one in its block is left out, so it's always the last thing there)
      case K.IfStatement: return this.ifs(s);
      case K.Block: this.line('do'); this.ind++; this.block(s.statements); this.ind--; this.line('end'); return;
      case K.ForStatement: return this.fors(s);
      case K.ForOfStatement: return this.forOf(s);
      case K.ForInStatement: {
        const nm = this.localName(null, s.initializer.declarations[0].name.text);
        this.boxed(() => { this.line(`for _, ${nm} in JS.keyList(${this.ex(s.expression)}) do`); this.loopBody(s.statement, null); this.line('end'); });
        return;
      }
      case K.WhileStatement: {
        this.ind++;
        const [pre, c] = this.sub(() => this.cond(s.expression));
        this.ind--;
        if (!pre.length) this.line(`while ${c} do`); else { this.line('while true do'); this.push(pre); this.ind++; this.line(`if not (${c}) then break end`); this.ind--; }
        this.loopBody(s.statement, null); this.line('end');
        return;
      }
      case K.DoStatement: {
        this.line('while true do'); this.loopBody(s.statement, null, true);
        this.ind++; this.line(`if not (${this.cond(s.expression)}) then break end`); this.ind--; this.line('end');
        return;
      }
      case K.BreakStatement: if (this.loop === 'try') this.line('return 2'); else this.line('break'); return;
      case K.ContinueStatement: if (this.loop === 'try') { this.line('return 3'); return; } if (this.loop?.upd) this.loop.upd(); this.line('continue'); return;
      case K.ThrowStatement: this.boxed(() => this.line(`JS.throw(${this.ex(s.expression)})`)); return;
      case K.TryStatement: return this.tries(s);
      case K.SwitchStatement: return this.switches(s);
      case K.ClassDeclaration: { const nm = this.localName(null, s.name.text); this.line(`local ${nm}`); this.classHead(s, nm); for (const m of s.members) if (!ts.isPropertyDeclaration(m) && !ts.isConstructorDeclaration(m)) this.classMember(s, m, nm); return; }
      default: throw this.fail(s, 'statement ' + K[s.kind]);
    }
  }
  vars(list) {
    for (const d of list.declarations) {
      const top = this.isTop(d), names = [];
      const all = (p) => (ts.isIdentifier(p) ? names.push(p) : p.elements.forEach((e) => { if (!ts.isOmittedExpression(e)) all(e.name); }));
      all(d.name);
      const early = (id) => top || this.early?.has(this.sym(id));
      const over = top && ts.isIdentifier(d.name) && this.o.luau[this.mod]?.[d.name.text];
      if (over) { this.line(`M${field(d.name.text)} = ${over.trim()}`); continue; }
      if (ts.isIdentifier(d.name)) {
        const ref = top ? `M${field(d.name.text)}` : this.localName(null, d.name.text), pre = early(d.name);
        if (!d.initializer) { this.line(pre ? `${ref} = nil` : `local ${ref}`); continue; }
        const was = this.tmp;
        const [lines, v] = this.sub(() => { this.ind++; const r = this.ex(d.initializer); this.ind--; return r; });
        if (!lines.length) this.line(`${pre ? '' : 'local '}${ref} = ${this.reindent(v)}`);
        else {
          if (!pre) this.line(`local ${ref}`);
          // (the new name could be one the initializer uses for something outside: rare enough to say so)
          this.line('do'); this.push(lines); this.ind++; this.line(`${ref} = ${v}`); this.ind--; this.line('end');
        }
        this.tmp = was;
        continue;
      }
      // a pattern
      const src = d.initializer;
      const anyEarly = names.some(early);
      if (!anyEarly && ts.isArrayBindingPattern(d.name) && ts.isArrayLiteralExpression(src) && !src.elements.some(ts.isSpreadElement) && d.name.elements.every((e) => ts.isBindingElement(e) && ts.isIdentifier(e.name) && !e.initializer && !e.dotDotDotToken) && src.elements.length === d.name.elements.length) {
        const vs = this.list(src.elements);
        this.line(`local ${names.map((x) => this.localName(null, x.text)).join(', ')} = ${vs.join(', ')}`);
        continue;
      }
      if (!anyEarly) this.line(`local ${names.map((x) => this.localName(null, x.text)).join(', ')}`);
      this.line('do'); this.ind++;
      let v = this.ex(src);
      if (!(ts.isIdentifier(src) || src.kind === K.ThisKeyword)) v = this.temp(ts.isArrayBindingPattern(d.name) && this.kindOf(src) !== 'array' ? `JS.iterable(${v})` : v);
      this.bind(d.name, v, () => true);
      this.ind--; this.line('end');
    }
  }
  reindent(v) { return v; }
  ifs(s) {
    const c = [];
    let cur = s, first = true, closers = 0;
    void c;
    for (;;) {
      const [pre, t] = this.sub(() => { if (!first) this.ind++; const r = this.cond(cur.expression); if (!first) this.ind--; return r; });
      if (pre.length && !first) { this.line('else'); this.push(pre); this.ind++; closers++; this.line(`if ${t} then`); }
      else if (pre.length) { this.line('do'); this.ind++; closers++; this.push(pre); this.line(`if ${t} then`); }
      else this.line(`${first ? 'if' : 'elseif'} ${t} then`);
      this.ind++; this.body(cur.thenStatement); this.ind--;
      first = false;
      const e = cur.elseStatement;
      if (!e) break;
      if (ts.isIfStatement(e)) { this.comments(e); cur = e; continue; }
      this.line('else'); this.ind++; this.body(e); this.ind--;
      break;
    }
    this.line('end');
    while (closers--) { this.ind--; this.line('end'); }
  }
  loopBody(s, upd, plain) {
    const was = this.loop;
    this.loop = { upd };
    this.ind++;
    if (upd || plain) { this.line('do'); this.ind++; this.body(s); this.ind--; this.line('end'); if (upd) upd(); } else this.body(s);
    this.ind--;
    this.loop = was;
  }
  writtenIn(sym, node) {
    let hit = false;
    const walk = (n) => {
      if (hit) return;
      if (ts.isBinaryExpression(n) && n.operatorToken.kind >= K.FirstAssignment && n.operatorToken.kind <= K.LastAssignment) { const f = (t) => { if (ts.isIdentifier(t) && this.sym(t) === sym) hit = true; else if (ts.isArrayLiteralExpression(t)) t.elements.forEach(f); }; f(n.left); }
      if ((ts.isPrefixUnaryExpression(n) || ts.isPostfixUnaryExpression(n)) && (n.operator === K.PlusPlusToken || n.operator === K.MinusMinusToken) && ts.isIdentifier(n.operand) && this.sym(n.operand) === sym) hit = true;
      ts.forEachChild(n, walk);
    };
    walk(node);
    return hit;
  }
  // Does this stay the same all through the loop?
  steady(n, body) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    if (ts.isNumericLiteral(n) || this.constant(n) !== undefined || n.kind === K.ThisKeyword) return true;
    if (ts.isIdentifier(n)) { const s = this.sym(n), d = this.decl(s); if (!d) return false; if (this.isTop(d) && !(d.parent?.flags & ts.NodeFlags.Const)) return false; return !this.writtenIn(s, body); }
    if (ts.isPropertyAccessExpression(n)) {
      if (n.expression.getText() === 'Math') return true;
      const nm = n.name.text, txt = n.expression.getText(), b = body.getText();
      if (!this.steady(n.expression, body)) return false;
      if (nm === 'length') return !['push', 'pop', 'shift', 'unshift', 'splice'].some((m) => b.includes(`${txt}.${m}(`)) && !b.includes(`${txt}.length =`);
      return !new RegExp(`\\.${nm}\\s*([-+*/]?=[^=]|\\+\\+|--)`).test(b);
    }
    if (ts.isBinaryExpression(n)) return this.steady(n.left, body) && this.steady(n.right, body);
    if (ts.isPrefixUnaryExpression(n)) return this.steady(n.operand, body);
    if (ts.isCallExpression(n) && ts.isPropertyAccessExpression(n.expression) && n.expression.expression.getText() === 'Math' && n.expression.name.text !== 'random') return n.arguments.every((a) => this.steady(a, body));
    if (ts.isElementAccessExpression(n)) return false;
    return false;
  }
  isInt(n) {
    while (ts.isParenthesizedExpression(n)) n = n.expression;
    const c = this.constant(n);
    if (c !== undefined) return Number.isInteger(c);
    if (ts.isPropertyAccessExpression(n)) return n.name.text === 'length';
    if (ts.isCallExpression(n)) return /^Math\.(floor|ceil|round|trunc)$/.test(n.expression.getText());
    if (ts.isBinaryExpression(n) && n.operatorToken.kind === K.BarToken) return true;
    return false;
  }
  fors(s) {
    const init = s.initializer, cond = s.condition, inc = s.incrementor;
    // for (let i = a; i < b; i++) -> for i = a, b - 1 do
    if (init && ts.isVariableDeclarationList(init) && cond && inc && ts.isBinaryExpression(cond) && ts.isIdentifier(init.declarations[0].name)) {
      const d = init.declarations[0], sy = this.sym(d.name), rest = init.declarations.slice(1);
      let step = null;
      if ((ts.isPostfixUnaryExpression(inc) || ts.isPrefixUnaryExpression(inc)) && ts.isIdentifier(inc.operand) && this.sym(inc.operand) === sy) step = inc.operator === K.PlusPlusToken ? 1 : -1;
      else if (ts.isBinaryExpression(inc) && ts.isIdentifier(inc.left) && this.sym(inc.left) === sy && this.constant(inc.right) !== undefined) { const v = this.constant(inc.right); if (inc.operatorToken.kind === K.PlusEqualsToken) step = v; if (inc.operatorToken.kind === K.MinusEqualsToken) step = -v; }
      const op = cond.operatorToken.kind, up = op === K.LessThanToken || op === K.LessThanEqualsToken, dn = op === K.GreaterThanToken || op === K.GreaterThanEqualsToken;
      if (step && ts.isIdentifier(cond.left) && this.sym(cond.left) === sy && (up && step > 0 || dn && step < 0) && !this.writtenIn(sy, s.statement) && this.steady(cond.right, s.statement) && rest.every((r) => ts.isIdentifier(r.name) && !this.writtenIn(this.sym(r.name), inc)) && ts.isIdentifier(d.name)) {
        const wrap = rest.length > 0;
        this.boxed(() => {
          if (wrap) { this.line('do'); this.ind++; }
          // (the others can use i's first value; and the limit can use them)
          const usesI = rest.some((r) => r.initializer && new RegExp(`\\b${d.name.text}\\b`).test(r.initializer.getText()));
          const nm = this.localName(null, d.name.text);
          let a = this.num(d.initializer);
          if (usesI) { this.line(`local ${nm} = ${a}`); a = nm; }
          for (const r of rest) this.line(`local ${this.localName(null, r.name.text)}${r.initializer ? ' = ' + this.ex(r.initializer) : ''}`);
          let b = this.num(cond.right, P.ADD);
          const whole = this.isInt(cond.right) && this.isInt(d.initializer) && Number.isInteger(step);
          if (op === K.LessThanToken) { const c = this.constant(cond.right); b = whole && c !== undefined ? num(c - 1) : `${b} - ${whole ? 1 : '1e-9'}`; }
          if (op === K.GreaterThanToken) b = `${b} + ${whole ? 1 : '1e-9'}`;
          this.line(`for ${nm} = ${a}, ${b}${step === 1 ? '' : `, ${num(step)}`} do`);
          this.loopBody(s.statement, null);
          this.line('end');
          if (wrap) { this.ind--; this.line('end'); }
        });
        return;
      }
    }
    this.line('do'); this.ind++;
    if (init) { if (ts.isVariableDeclarationList(init)) this.vars(init); else this.boxed(() => this.effect(init)); }
    const upd = inc ? () => this.boxed(() => this.effect(inc)) : null;
    if (cond) {
      this.ind++;
      const [pre, c] = this.sub(() => this.cond(cond));
      this.ind--;
      if (!pre.length) this.line(`while ${c} do`); else { this.line('while true do'); this.push(pre); this.ind++; this.line(`if not (${c}) then break end`); this.ind--; }
    } else this.line('while true do');
    this.loopBody(s.statement, upd);
    this.line('end');
    this.ind--; this.line('end');
  }
  forOf(s) {
    const decl = s.initializer.declarations[0], nm = decl.name, src = s.expression;
    this.boxed(() => {
      let head;
      const k = this.kindOf(src), v = ts.isIdentifier(nm) ? this.localName(null, nm.text) : '_v';
      const srcText = this.ex(src);
      // [k, v] of a Map, or of Object.entries: straight from it, with no pairs made
      const pair = ts.isArrayBindingPattern(nm) && nm.elements.length === 2 && nm.elements.every((e) => ts.isBindingElement(e) && !e.initializer && !e.dotDotDotToken);
      const tn = this.type(src)?.symbol?.name;
      let body = null;
      if (pair && ts.isCallExpression(src) && src.expression.getText() === 'Object.entries') {
        const a = nm.elements.map((e, i) => (ts.isIdentifier(e.name) ? this.localName(null, e.name.text) : `_v${i}`));
        head = `for ${a.join(', ')} in JS.entriesOf(${this.args(src.arguments)[0]}) do`;
        body = () => nm.elements.forEach((e, i) => { if (!ts.isIdentifier(e.name)) this.bind(e.name, `_v${i}`); });
      } else if (pair && tn === 'Map') {
        const a = nm.elements.map((e, i) => (ts.isIdentifier(e.name) ? this.localName(null, e.name.text) : `_v${i}`));
        head = `for ${a.join(', ')} in JS.mapPairs(${srcText}) do`;
        body = () => nm.elements.forEach((e, i) => { if (!ts.isIdentifier(e.name)) this.bind(e.name, `_v${i}`); });
      } else {
        head = k === 'array' ? `for _, ${v} in JS.nextItem, ${srcText}, -1 do` : `for _, ${v} in JS.of(${srcText}) do`;
        if (!ts.isIdentifier(nm)) body = () => this.bind(nm, '_v');
      }
      this.line(head);
      if (body) { this.ind++; body(); this.ind--; }
      this.loopBody(s.statement, null);
      this.line('end');
    });
  }
  switches(s) {
    this.boxed(() => {
      const v = this.temp(this.ex(s.expression));
      const cl = s.caseBlock.clauses;
      let labels = [], first = true, opened = false, isDefault = false;
      cl.forEach((c, i) => {
        if (ts.isDefaultClause(c)) isDefault = true; else labels.push(this.ex(c.expression, P.CAT));
        if (!c.statements.length && i < cl.length - 1) return;
        let st = [...c.statements];
        if (st.length === 1 && ts.isBlock(st[0])) st = [...st[0].statements];
        const last = st[st.length - 1];
        const ends = last && (ts.isBreakStatement(last) || ts.isReturnStatement(last) || ts.isContinueStatement(last) || ts.isThrowStatement(last));
        if (!ends && i < cl.length - 1) throw this.fail(c, 'a case that falls through');
        if (last && ts.isBreakStatement(last)) st.pop();
        const inner = (n) => { if (ts.isBreakStatement(n)) throw this.fail(n, 'break inside a case'); if (!ts.isIterationStatement(n, false) && !ts.isFunctionLike(n) && !ts.isSwitchStatement(n)) ts.forEachChild(n, inner); };
        st.forEach(inner);
        if (isDefault) this.line(first ? 'do' : 'else'); else this.line(`${first ? 'if' : 'elseif'} ${labels.map((l) => `${v} == ${l}`).join(' or ')} then`);
        opened = true;
        this.ind++; this.block(st); this.ind--;
        first = false; labels = []; isDefault = false;
      });
      if (opened) this.line('end');
    });
  }
  tries(s) {
    this.line('do'); this.ind++;
    const id = ++this.tmp, ok = `_ok${id}`, sg = `_s${id}`, vl = `_v${id}`;
    const inside = (b, pre) => {
      const was = [this.fnTry, this.loop, this.tmp];
      this.fnTry = true; this.loop = this.loop ? 'try' : null; this.ind++;
      pre?.();
      this.block(b.statements); this.ind--;
      [this.fnTry, this.loop, this.tmp] = was;
    };
    this.line(`local ${ok}, ${sg}, ${vl} = JS.pcall(function()`);
    inside(s.tryBlock);
    this.line('end)');
    const c = s.catchClause;
    if (c) {
      this.line(`if not ${ok} then`); this.ind++;
      this.line(`JS.caught(${sg})`);
      this.line(`${ok}, ${sg}, ${vl} = JS.pcall(function()`);
      inside(c.block, () => { if (c.variableDeclaration) this.line(`local ${this.localName(null, c.variableDeclaration.name.text)} = JS.errorOf(${sg})`); });
      this.line('end)');
      this.ind--; this.line('end');
    }
    if (s.finallyBlock) { this.line('do'); this.ind++; this.block(s.finallyBlock.statements); this.ind--; this.line('end'); }
    this.line(`if not ${ok} then error(${sg}, 0) end`);
    this.line(`if ${sg} == 1 then ${this.fnTry ? `return 1, ${vl}` : `return ${vl}`} end`);
    if (this.loop) {
      this.line(`if ${sg} == 2 then ${this.loop === 'try' ? 'return 2' : 'break'} end`);
      this.line(`if ${sg} == 3 then`); this.ind++; if (this.loop === 'try') this.line('return 3'); else { this.loop.upd?.(); this.line('continue'); } this.ind--; this.line('end');
    }
    this.ind--; this.line('end');
  }
}

module.exports = { Transpiler, luaStr, field };
