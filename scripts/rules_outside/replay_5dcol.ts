// Replays the Kairos rules-check games in 5dcol's core and prints its move targets at every position.
import { readFileSync } from 'node:fs'
import { Multiverse, Board, Pieces, Player } from './src/index.ts'
const lines = readFileSync(process.argv[2], 'utf8').split('\n').filter(l => l.startsWith('G '))
const F = 'abcdefgh'
const tok = /\((-?\d+)T(-?\d+)\)([a-h])([1-8])(?:\((-?\d+)T(-?\d+)\))?([a-h])([1-8])/
const toCol = (l: number) => Multiverse.parseLine(String(l))
const fromCol = (l: number) => (l < 0 ? l + 1 : l)
let mv: any = null, player = Player.W, prev: string | null = null, bad = 0
const key = (c: any) => `${fromCol(c.l)},${c.t},${c.x},${7 - c.y}`
for (let i = 0; i < lines.length; i++) {
  const s = lines[i].split(' moves')[1].trim()
  const toks = s ? s.split(/\s+/) : []
  let start = 0
  if (prev !== null && mv && s.startsWith(prev)) start = prev ? prev.split(/\s+/).length : 0
  else { mv = Multiverse.createInitial(); player = Player.W }
  let ok = true
  for (let k = start; k < toks.length && ok; k++) {
    const t = toks[k]
    if (t === 'submit') { player = player === Player.W ? Player.B : Player.W; continue }
    const m = tok.exec(t)
    if (!m) { ok = false; break }
    const from = { l: toCol(+m[1]), t: +m[2], x: F.indexOf(m[3]), y: 8 - +m[4] }
    const to = { l: toCol(m[5] !== undefined ? +m[5] : +m[1]), t: m[6] !== undefined ? +m[6] : +m[2], x: F.indexOf(m[7]), y: 8 - +m[8] }
    try { mv = Multiverse.applyMove({ from, to }, player, mv) } catch (e: any) { ok = false; console.log(`X ${i} ${t} ${e.message}`) }
  }
  prev = s
  if (!ok) { bad++; mv = null; prev = null; continue }
  const out: string[] = []
  for (const [l, line] of Multiverse.getLineEntries(mv)) {
    if (!line) continue
    const end = Multiverse.getTimelineEnd(mv, l)
    if (!end || end.player !== player) continue
    const board = Multiverse.getBoard(mv, { l, t: end.t }, player)
    if (!board) continue
    for (let x = 0; x < 8; x++) for (let y = 0; y < 8; y++) {
      const from = { l, t: end.t, x, y }
      if (Pieces.getPlayer(Board.getPiece(from, board)) !== player) continue
      for (const to of Multiverse.getMoveTargets(mv, from, player)) out.push(key(from) + '>' + key(to))
    }
  }
  console.log(`P ${i} ` + [...new Set(out)].join(' '))
}
console.error('failed', bad)
