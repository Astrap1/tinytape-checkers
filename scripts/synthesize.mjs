import fs from 'node:fs';
// Node 24: run with --experimental-wasm-exnref.
// Generic synthesis only; ABC/PDK technology mapping runs in the shuttle CI.
import {runYosys} from '../.tools/yosys/node_modules/@yowasp/yosys/gen/bundle.js';
let log='';
const collect = bytes => { if(bytes) log += new TextDecoder().decode(bytes); };
const files = {
  'alien_scene.v':fs.readFileSync('src/alien_scene.v','utf8'),
  'project.v':fs.readFileSync('src/project.v','utf8'),
  'hvsync_generator.v':fs.readFileSync('src/hvsync_generator.v','utf8')
};
fs.mkdirSync('build',{recursive:true});
try {
  const result = await runYosys(['-p',
    'read_verilog project.v alien_scene.v hvsync_generator.v; synth -noabc -top tt_um_astrap1_tinytape_checkers; check -assert; stat; write_verilog -noattr generic_netlist.v'],
    files,{stdout:collect,stderr:collect});
  fs.writeFileSync('build/generic_netlist.v',result['generic_netlist.v']);
  fs.writeFileSync('build/synthesis.log',log);
  console.log(log.slice(-4500));
} catch(error) {
  fs.writeFileSync('build/synthesis.log',log);
  console.error(log.slice(-4500));
  throw error;
}
