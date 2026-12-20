// Replays the Kairos rules-check games in 5d-chess-js and prints its move list at every position.
const fs = require('fs');
const Chess = require(process.argv[2]);
const lines = fs.readFileSync(process.argv[3], 'utf8').split('\n').filter(l => l.startsWith('G '));
const FILES = 'abcdefgh';
const tok = /\((-?\d+)T(-?\d+)\)([a-h])([1-8])(?:\((-?\d+)T(-?\d+)\))?([a-h])([1-8])(?:=?([QRBNqrbn]))?/;
let c = null, prev = null, bad = 0;
const key = p => `${p.timeline},${p.turn},${FILES.indexOf(p.coordinate[0])},${p.rank - 1}`;
const listMoves = () => {
  const s = new Set();
  for (const m of c.moves('object', false, false, false)) s.add(key(m.start) + '>' + key(m.end));
  return [...s];
};
for (let i = 0; i < lines.length; i++) {
  const mv = lines[i].split(' moves')[1].trim();
  const toks = mv ? mv.split(/\s+/) : [];
  let start = 0;
  if (prev !== null && mv.startsWith(prev) && c) { start = prev ? prev.split(/\s+/).length : 0; }
  else { c = new Chess(); c.skipDetection = true; c.reset('turn_zero'); start = 0; }
  let ok = true;
  for (let k = start; k < toks.length && ok; k++) {
    const t = toks[k];
    if (t === 'submit') { try { c.submit(); } catch (e) { ok = false; } continue; }
    const m = tok.exec(t);
    if (!m) { ok = false; break; }
    const sl = +m[1], st = +m[2], sx = FILES.indexOf(m[3]), sy = +m[4] - 1;
    const el = m[5] !== undefined ? +m[5] : sl, et = m[6] !== undefined ? +m[6] : st;
    const ex = FILES.indexOf(m[7]), ey = +m[8] - 1;
    const want = `${sl},${st},${sx},${sy}>${el},${et},${ex},${ey}`;
    const cand = c.moves('object', false, false, false).filter(o => key(o.start) + '>' + key(o.end) === want);
    if (!cand.length) { ok = false; console.log(`X ${i} no-match ${t}`); break; }
    let pick = cand[0];
    if (m[9]) pick = cand.find(o => o.promotion && o.promotion.toUpperCase().startsWith(m[9].toUpperCase())) || pick;
    try { c.move(pick); } catch (e) { ok = false; console.log(`X ${i} move-error ${t} ${e.message}`); }
  }
  prev = mv;
  if (!ok) { bad++; c = null; prev = null; continue; }
  console.log(`P ${i} ` + listMoves().join(' '));
}
console.error('failed', bad);
