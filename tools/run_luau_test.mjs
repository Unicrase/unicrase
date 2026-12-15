import { LuauState } from '/tmp/lw/node_modules/luau-web/src/index.js';
import fs from 'node:fs';

const file = process.argv[2];
if (!file) throw new Error('usage: node tools/run_luau_test.mjs FILE');
const source = fs.readFileSync(file, 'utf8');
const state = await LuauState.createAsync();
const chunk = state.loadstring(source, file, false);
if (typeof chunk === 'string') throw new Error(`Luau compile failed: ${chunk}`);
const result = chunk();
if (result && typeof result.then === 'function') await result;
state.destroy();
console.log(`LUAU TEST OK: ${file}`);
