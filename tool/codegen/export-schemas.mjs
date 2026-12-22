#!/usr/bin/env node
/**
 * export-schemas.mjs — DSH typert schema -> JSON Schema exporter (codegen stage 1).
 *
 * Source of truth (dsh >= 0.1.2-alpha): the runtime typert contributions
 * (`lib/typert.host.js`, export `TYPERT`) shipped by every @deepseek-ai package
 * under the installed dsh's node_modules. Each contribution lists `invocations`
 * (= the `<ns>/<method>` remote endpoints) whose parameter and result codecs
 * carry live zod schemas.
 *
 * dsh 0.1.x deleted @deepseek-ai/dsh-host-apiproxy (the old zod runtime this
 * script imported; see the upstream note "unary-apiproxy-remote-migration"):
 * unary RPC moved onto typert remotes owned by business packages. This stage
 * therefore:
 *
 *   1. discovers every shipped lib/typert.host.js under the installed dsh,
 *   2. converts each endpoint's parameter codecs + result codec with
 *      z.toJSONSchema (same io:'output' posture as the apiproxy era) and a
 *      cleanup pass (drop $schema/readOnly, collapse brand intersections
 *      `allOf:[{string},{}]` to the primitive side),
 *   3. writes one JSON file per package domain into tool/codegen/schemas/,
 *      plus per-endpoint synthesized <Endpoint>Args wrappers (the literal wire
 *      `{args:{...}}` payload contract), and manifest.json with the frozen
 *      endpoint registry (slash names, stream modes, parameter wire names).
 *
 * Run: node tool/codegen/export-schemas.mjs [--dsh-root <path>]
 */
import { writeFileSync, mkdirSync, readdirSync, rmSync, statSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';

const arg = process.argv.indexOf('--dsh-root');
const DSH_ROOT = arg > 0 ? process.argv[arg + 1]
  : path.join(process.env.HOME ?? '', '.local/lib/node_modules/@deepseek-ai/dsh');
const NM = path.join(DSH_ROOT, 'node_modules');

const require = createRequire(import.meta.url);
const zodPkg = require(path.join(NM, 'zod/package.json'));
const dshPkg = require(path.join(DSH_ROOT, 'package.json'));
const { z } = await import(path.join(NM, 'zod/index.js'));

// io:'output' mirrors the consumer side (server responses and echo payloads).
// reused:'inline' keeps the artifacts $ref-free like the apiproxy era;
// cycles:'replace' degrades self-referential tails to open schemas instead of
// emitting $ref/$defs the Dart emitter cannot consume.
const toJSONSchema = (schema) => z.toJSONSchema(schema, {
  io: 'output',
  unrepresentable: 'any',
  cycles: 'replace',
  reused: 'inline',
});

/** Strip $schema/readOnly markers and collapse brand allOf to the solid side. */
function clean(node) {
  if (Array.isArray(node)) return node.map(clean);
  if (!node || typeof node !== 'object') return node;
  const out = {};
  for (const [k, v] of Object.entries(node)) {
    if (k === '$schema' || k === 'readOnly' || v === null) continue;
    out[k] = clean(v);
  }
  if (Array.isArray(out.allOf)) {
    const solid = out.allOf.filter((m) => m && typeof m === 'object' && Object.keys(m).length > 0);
    if (solid.length === 1) return solid[0];
  }
  return out;
}

// zod 4.5.4 emits $ref/$defs for reused subschemas even with reused:'inline'
// (4.4.3 did not). The Dart emitter is $ref-free by design, so inline every
// ref against its $defs target; def-level re-entry (reuse cycles) degrades to
// open schemas so expansion stays finite.
// dsh 0.2.1 additionally redefined JsonValue onto zod 4.6's native z.json(),
// which emits root self-references as `{'$ref':'#'}` — degrade those to open
// schemas too (same finite-expansion posture as def-level re-entry).
function resolveRefs(node, defs, active = new Set(), depth = 0) {
  if (depth > 64) return {};
  if (Array.isArray(node)) return node.map((n) => resolveRefs(n, defs, active, depth + 1));
  if (!node || typeof node !== 'object') return node;
  const ref = node.$ref;
  if (ref === '#') return {};
  if (typeof ref === 'string' && ref.startsWith('#/$defs/')) {
    const name = ref.slice('#/$defs/'.length);
    const target = defs[name];
    if (target === undefined || active.has(name)) return {};
    return resolveRefs(target, defs, new Set([...active, name]), depth + 1);
  }
  const out = {};
  for (const [k, v] of Object.entries(node)) {
    if (k === '$defs') continue;
    out[k] = resolveRefs(v, defs, active, depth + 1);
  }
  return out;
}

const convert = (schema) => {
  const raw = toJSONSchema(schema);
  return clean(resolveRefs(raw, raw.$defs ?? {}));
};

// dsh >= 0.1.6-alpha.2 ships codecs lazily: `schema` may be absent and the
// live zod instance is produced by the memoized `create()` factory instead.
const schemaOf = (codec) => {
  if (codec?.schema) return codec.schema;
  if (typeof codec?.create === 'function') return codec.create();
  return undefined;
};

const symbolName = (symbol) => (symbol.includes('#') ? symbol.split('#').pop() : symbol);
const pascal = (s) => s.split(/[^A-Za-z0-9]+/).filter(Boolean).map((p) => p[0].toUpperCase() + p.slice(1)).join('');
const endpointSuffix = (endpoint) => pascal(endpoint.replaceAll('/', ' '));

// ── discover + collect ──────────────────────────────────────────────────────
const atAi = path.join(NM, '@deepseek-ai');
const packages = readdirSync(atAi)
  .filter((f) => f.startsWith('dsh-'))
  .map((f) => ({ dir: f, typert: path.join(atAi, f, 'lib', 'typert.host.js') }))
  .filter((p) => { try { return statSync(p.typert).isFile(); } catch { return false; } });

const schemasDir = path.join(process.cwd(), 'tool/codegen/schemas');
mkdirSync(schemasDir, { recursive: true });
for (const old of readdirSync(schemasDir)) {
  if (old.endsWith('.json')) rmSync(path.join(schemasDir, old));
}

const manifest = {
  generatedAt: new Date().toISOString(),
  dshVersion: dshPkg.version,
  zodVersion: zodPkg.version,
  source: 'typert-runtime',
  methodCount: 0,
  methods: [],
  endpoints: [],
  modules: {},
};

let total = 0;
const failures = [];

for (const pkg of packages) {
  const { TYPERT } = await import(pkg.typert);
  const invocations = TYPERT?.invocations ?? [];
  if (!Array.isArray(invocations) || invocations.length === 0) continue;
  const domain = pkg.dir.replace(/^dsh-/, '');
  const doc = { module: domain, dshVersion: dshPkg.version, schemas: {} };
  const named = new Map(); // typeSymbol -> emitted schema name

  const put = (name, node) => {
    if (doc.schemas[name]) return name; // first symbol wins (shared types)
    doc.schemas[name] = node;
    total++;
    return name;
  };

  const namedFor = (codec) => {
    const schema = schemaOf(codec);
    if (!codec?.typeSymbol || !schema) return null;
    if (named.has(codec.typeSymbol)) return named.get(codec.typeSymbol);
    const name = symbolName(codec.typeSymbol);
    try {
      put(name, convert(schema));
    } catch (e) {
      failures.push(`${domain}#${name}: ${e.message}`);
      put(name, {});
    }
    named.set(codec.typeSymbol, name);
    return name;
  };

  for (const inv of invocations) {
    const endpoint = `${inv.namespace}/${inv.method}`;
    const entry = {
      endpoint,
      package: pkg.dir,
      mode: inv.mode === 'stream' ? 'stream' : 'unary',
      parameters: [],
      resultSchema: null,
    };
    // Synthesize the literal wire args object: {<wire>: <param schema>}.
    const argsProps = {};
    const argsRequired = [];
    for (const p of inv.parameters ?? []) {
      const wire = p.wire ?? p.name;
      const schemaName = namedFor(p.codec);
      let node = null;
      try {
        node = convert(schemaOf(p.codec));
      } catch (e) {
        failures.push(`${domain}#${endpoint} param ${wire}: ${e.message}`);
      }
      entry.parameters.push({ name: p.name, wire, source: p.source ?? 'json', schema: schemaName });
      argsProps[wire] = node ?? {};
      argsRequired.push(wire);
    }
    if (inv.parameters?.length) {
      argsRequired.sort();
      put(`${endpointSuffix(endpoint)}Args`, {
        type: 'object', properties: argsProps, required: argsRequired, additionalProperties: false,
      });
    }
    if (schemaOf(inv.result) && inv.result.typeSymbol && !inv.result.typeSymbol.endsWith('#void')) {
      entry.resultSchema = namedFor(inv.result);
    }
    manifest.endpoints.push(entry);
  }

  manifest.modules[domain] = Object.keys(doc.schemas).sort();
  writeFileSync(path.join(schemasDir, domain + '.json'), JSON.stringify(doc, null, 2) + '\n');
}

manifest.endpoints.sort((a, b) => a.endpoint.localeCompare(b.endpoint));
manifest.methods = manifest.endpoints.map((e) => e.endpoint);
manifest.methodCount = manifest.methods.length;

writeFileSync(path.join(schemasDir, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
console.log(`exported ${total} schemas from ${Object.keys(manifest.modules).length} typert packages (dsh ${dshPkg.version}, zod ${zodPkg.version}) -> ${schemasDir}`);
if (failures.length) { console.error('conversion failures:'); failures.forEach((f) => console.error('  ' + f)); }
console.log(`endpoint registry: ${manifest.methodCount} endpoints (${manifest.endpoints.filter((e) => e.mode === 'stream').length} stream)`);
process.exit(failures.length ? 1 : 0);
