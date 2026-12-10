// =====================================================================
// Reconstruieste imprumuturile (188) si penalitatile (34) din Anexa B.
// Fisierul lab_Anexa_B_date.sql distribuit cu indrumarul nu a fost disponibil;
// partea tiparita in Anexa B este copiata exact, iar imprumuturile si
// penalitatile sunt generate astfel incat rezultatele afisate in lucrari si
// in Anexa C sa fie reproduse (totaluri pe cititori, pe carti, pe categorii,
// intarzieri, penalitati neplatite). Generatorul este determinist (seed).
// Utilizare (din radacina proiectului):
//   node scripts/date/genereaza-imprumuturi.mjs 1 imprumuturi.sql penalitati.sql
// Cele doua fisiere rezultate sunt sectiunile 10 si 12 din sql/lab_Anexa_B_date.sql.
// Studentii NU au nevoie de acest script: datele sunt deja in sql/.
// =====================================================================
import fs from 'node:fs';

const SEED0 = Number(process.argv[2] ?? 1);
let seed = SEED0;
const rnd = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
const ri = (a, b) => a + Math.floor(rnd() * (b - a + 1));
const pick = (arr) => arr[Math.floor(rnd() * arr.length)];
const shuffle = (a) => { for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(rnd() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };

const DAY = 86400000;
const D = (s) => Math.round(Date.UTC(+s.slice(0, 4), +s.slice(5, 7) - 1, +s.slice(8, 10)) / DAY);
const S = (d) => new Date(d * DAY).toISOString().slice(0, 10);
const AZI = D('2026-12-10'); // data de referinta pentru verificarea suprapunerilor cu imprumuturile in curs

// ---- datele de referinta (Anexa B) ----
const CAT = { 1: { zile: 14, max: 3, pen: 0.5 }, 2: { zile: 30, max: 5, pen: 0.5 }, 3: { zile: 21, max: 3, pen: 0.5 }, 4: { zile: 14, max: 2, pen: 1 } };
const CITITOR_CAT = { 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 2, 9: 2, 10: 2, 11: 3, 12: 3, 13: 4, 14: 4, 15: 1, 16: 1, 17: 1, 18: 1 };
const INSCRIERE = { 1: '2024-10-02', 2: '2024-10-03', 3: '2024-10-03', 4: '2024-10-07', 5: '2025-02-17', 6: '2025-02-20', 7: '2024-10-10', 8: '2018-09-15', 9: '2010-10-01', 10: '2020-03-02', 11: '2022-01-10', 12: '2023-05-15', 13: '2025-01-20', 14: '2025-06-01', 15: '2025-10-06', 16: '2021-10-04', 17: '2025-10-08', 18: '2025-10-09' };
// exemplar -> carte; starea curenta
const EX_CARTE = {}; const EX_STARE = {};
const exemplare = [[1,1],[2,1],[3,1,'CASAT'],[4,1,'UZAT'],[5,2],[6,2],[7,3],[8,3],[9,3],[10,4],[11,4],[12,5],[13,5],[14,6],[15,6],[16,6,'DETERIORAT'],[17,7],[18,7],[19,8],[20,8],[21,8,'PIERDUT'],[22,9],[23,9],[24,10],[25,10],[26,11],[27,12],[28,12],[29,13],[30,14],[31,14],[32,15],[33,16],[34,17],[35,17],[36,18],[37,18],[38,19],[39,19],[40,20],[41,21],[42,21],[43,22],[44,22],[45,23],[46,23],[47,24],[48,24],[49,24],[50,25],[51,25],[52,26],[53,26],[54,26],[55,27],[56,28]];
for (const [e, c, s] of exemplare) { EX_CARTE[e] = c; EX_STARE[e] = s ?? 'BUN'; }
const copiiCarte = (c) => exemplare.filter((x) => x[1] === c).map((x) => x[0]);

// ---- imprumuturile in curs (pk 176-188), relative la SYSDATE: [exemplar, cititor, bibliotecar, -n] ----
const CURENTE = [
  [41, 8, 4, 45], [30, 3, 4, 40],          // date in Anexa B
  [1, 1, 3, 10],   // Ion, Popescu Andrei, in termen (9.2.1, 11.2)
  [14, 6, 2, 20],  // Baltagul (9.2.6), restant
  [19, 10, 4, 12], // 1984, in termen, fara rezervare activa (11.2: prelungirea reuseste)
  [26, 2, 3, 30],  // Plumb, restant (12.13)
  [33, 17, 4, 25], // Cainele din Baskerville, restant
  [55, 18, 2, 8],  // Masini electrice
  [36, 13, 3, 5],  // Database System Concepts
  [45, 7, 4, 18],  // Introduction to Algorithms, restant
  [47, 5, 2, 3],   // Analiza matematica
  [52, 14, 3, 6],  // Masurari electrice
  [5, 4, 4, 2],    // Padurea spanzuratilor
];
// zilele de intarziere ale celor in curs (pentru numarul de restante: 6)
const restante = CURENTE.filter(([e, c, b, n]) => n > CAT[CITITOR_CAT[c]].zile).length;
if (restante !== 6) throw new Error('restante in curs: ' + restante);

// ---- tintele (din rezultatele indrumarului) ----
// imprumuturi incheiate pe cititor (total minus cele in curs)
const TOTAL_CITITOR = { 1: 13, 2: 12, 3: 10, 4: 16, 5: 14, 6: 25, 7: 11, 8: 14, 9: 11, 10: 11, 11: 13, 12: 12, 13: 8, 14: 5, 15: 0, 16: 3, 17: 6, 18: 4 };
// imprumuturi pe carte (total)
const TOTAL_CARTE = { 1: 21, 6: 18, 3: 17, 8: 14, 14: 13, 18: 13, 21: 12, 22: 10, 19: 3, 23: 3, 20: 2, 29: 0,
  2: 6, 4: 6, 5: 5, 7: 5, 9: 5, 10: 3, 11: 4, 12: 4, 13: 2, 15: 2, 16: 4, 17: 4, 24: 4, 25: 2, 26: 3, 27: 2, 28: 1 };
const CATEG = { 1: { n: 105, sum: [1087, 1097], late: 16 }, 2: { n: 34, sum: [601, 603], late: 7 }, 3: { n: 25, sum: [459, 461], late: 7 }, 4: { n: 11, sum: [153, 153], late: 4 } };

// ---- imprumuturile incheiate cu date fixe: {pk?, data, ex?, cit?, bib?, ret?} ----
const FIX = [
  { pk: 1, d: '2025-03-14', ex: 4, cit: 5, bib: 4, ret: '2025-03-24' },
  { pk: 2, d: '2025-03-20', ex: 9, cit: 13, bib: 3, ret: '2025-03-26' },
  { pk: 8, d: '2025-03-30', cat: 1, ret: '2025-05-02' },  // penalitate 9.50, neplatita
  { pk: 13, d: '2025-04-24', cat: 1, ret: '2025-05-22' }, // 7.00, platita a doua zi
  { pk: 16, d: '2025-05-15', cat: 1, ret: '2025-06-12' }, // 7.00, neplatita
  { pk: 135, d: '2026-06-04', ex: 41, cit: 5, bib: 4, ret: '2026-06-06' },
  { pk: 136, d: '2026-06-05', ex: 2, cit: 17, bib: 4, ret: '2026-06-14' },
  { pk: 137, d: '2026-06-05', ex: 4, cit: 9, bib: 2, ret: '2026-07-17' },
  { pk: 138, d: '2026-06-10', ex: 43, cit: 3, bib: 4, ret: '2026-07-03' },
  { pk: 139, d: '2026-06-11', ex: 12, cit: 11, bib: 3, ret: '2026-07-22' },
  { pk: 140, d: '2026-06-11', ex: 31, cit: 7, bib: 4, ret: '2026-06-13' },
  { pk: 141, d: '2026-06-18', ex: 10, cit: 4, bib: 4, ret: '2026-07-06' },
  { pk: 142, d: '2026-06-24', ex: 35, cit: 6, bib: 2, ret: '2026-07-03' },
  { pk: 143, d: '2026-06-27', ex: 16, cit: 1, bib: 2, ret: '2026-07-01' },
  { pk: 144, d: '2026-06-29', ex: 14, cit: 5, bib: 4, ret: '2026-07-06' },
  // istoricul exemplarului BIB-0001 (8.2.5)
  { d: '2025-03-25', ex: 1, ret: '2025-04-11' },
  { d: '2025-09-07', ex: 1, ret: '2025-10-09' },
  { d: '2026-01-08', ex: 1, ret: '2026-01-11' },
  { d: '2026-05-30', ex: 1, ret: '2026-06-13' },
  { d: '2026-08-13', ex: 1, ret: '2026-08-19' },
  // rezervarile onorate
  { d: '2026-03-12', book: 8, cit: 3 },
  { d: '2026-05-05', book: 12, cit: 4 },
  { d: '2026-09-18', ex: 37, cit: 9 },
];
// segmentele de date: [pk_de_la, pk_pana_la, data_min, data_max]
const SEGMENTE = [
  [3, 7, '2025-03-20', '2025-03-30'],
  [9, 12, '2025-04-01', '2025-04-24'],
  [14, 15, '2025-04-24', '2025-05-15'],
  [17, 27, '2025-05-15', '2025-06-30'],
  [28, 56, '2025-07-01', '2025-09-30'],
  [57, 81, '2025-10-01', '2025-12-22'],
  [82, 120, '2026-01-05', '2026-03-31'],
  [121, 134, '2026-04-01', '2026-05-31'],
  [145, 168, '2026-07-01', '2026-09-30'],
  [169, 175, '2026-10-01', '2026-11-13'],
];

function incearca() {
  // 1. datele (sortate), cu ancorele fixe
  const L = Array.from({ length: 176 }, () => null); // index = pk
  for (const f of FIX) if (f.pk) L[f.pk] = { ...f, d: D(f.d), ret: f.ret ? D(f.ret) : null };
  const fara = FIX.filter((f) => !f.pk);
  for (const [a, b, x, y] of SEGMENTE) {
    const fixeAici = fara.filter((f) => D(f.d) >= D(x) && D(f.d) <= D(y) && !(D(f.d) === D(y) && b === 7));
    const n = b - a + 1;
    const date = fixeAici.map((f) => ({ ...f, d: D(f.d), ret: f.ret ? D(f.ret) : null }));
    while (date.length < n) date.push({ d: ri(D(x), D(y)) });
    if (date.length > n) return null;
    date.sort((p, q) => p.d - q.d);
    date.forEach((o, i) => { L[a + i] = o; });
  }
  for (let pk = 1; pk <= 175; pk++) if (!L[pk]) throw new Error('lipsa ' + pk);
  for (let pk = 2; pk <= 175; pk++) if (L[pk].d < L[pk - 1].d) return null;

  // 2. cititorii: cote de imprumuturi incheiate
  const curPeCit = {}; for (const c of CURENTE) curPeCit[c[1]] = (curPeCit[c[1]] ?? 0) + 1;
  const cota = {}; for (const c in TOTAL_CITITOR) cota[c] = TOTAL_CITITOR[c] - (curPeCit[c] ?? 0);
  for (let pk = 1; pk <= 175; pk++) if (L[pk].cit) cota[L[pk].cit]--;
  for (const c in cota) if (cota[c] < 0) throw new Error('cota negativa ' + c);
  // ordinea: loc cu restrictii (date de inscriere) intai
  const libere = [];
  for (let pk = 1; pk <= 175; pk++) if (!L[pk].cit) libere.push(pk);
  shuffle(libere);
  for (const pk of libere) {
    const o = L[pk];
    let cand = Object.keys(cota).map(Number).filter((c) => cota[c] > 0 && D(INSCRIERE[c]) <= o.d
      && !(c === 16 && o.d > D('2025-09-30')) && (!o.cat || CITITOR_CAT[c] === o.cat));
    if (!cand.length) return null;
    // ponderat dupa cota ramasa
    const tot = cand.reduce((s, c) => s + cota[c], 0); let r = rnd() * tot; let ales = cand[0];
    for (const c of cand) { r -= cota[c]; if (r <= 0) { ales = c; break; } }
    o.cit = ales; cota[ales]--;
  }

  // 3. duratele, pe categorii
  for (const k of [1, 2, 3, 4]) {
    const lst = []; for (let pk = 1; pk <= 175; pk++) if (CITITOR_CAT[L[pk].cit] === k) lst.push(L[pk]);
    if (lst.length !== CATEG[k].n) return null;
    const z = CAT[k].zile;
    const fixe = lst.filter((o) => o.ret != null);
    const lateFix = fixe.filter((o) => o.ret - o.d > z).length;
    const lib = lst.filter((o) => o.ret == null);
    const deLate = CATEG[k].late - lateFix; if (deLate < 0 || deLate > lib.length) return null;
    shuffle(lib);
    lib.forEach((o, i) => { o.late = i < deLate; o.dur = o.late ? z + ri(1, 16) : ri(Math.max(1, Math.round(z * 0.15)), z); });
    const sumFix = fixe.reduce((s, o) => s + (o.ret - o.d), 0);
    let sum = sumFix + lib.reduce((s, o) => s + o.dur, 0);
    for (let it = 0; it < 20000 && (sum < CATEG[k].sum[0] || sum > CATEG[k].sum[1]); it++) {
      const o = pick(lib); const pas = sum < CATEG[k].sum[0] ? 1 : -1;
      const nd = o.dur + pas;
      if (o.late ? (nd > z && nd <= z + 25) : (nd >= 1 && nd <= z)) { o.dur = nd; sum += pas; }
    }
    if (sum < CATEG[k].sum[0] || sum > CATEG[k].sum[1]) return null;
    for (const o of lib) o.ret = o.d + o.dur;
  }
  for (let pk = 1; pk <= 175; pk++) if (L[pk].ret > D('2026-11-30')) return null;

  // 4. concurenta pe cititor (inclusiv cele in curs, la AZI)
  const interv = {};
  for (let pk = 1; pk <= 175; pk++) (interv[L[pk].cit] ??= []).push([L[pk].d, L[pk].ret]);
  for (const [e, c, b, n] of CURENTE) (interv[c] ??= []).push([AZI - n, AZI + 60]);
  for (const c in interv) {
    const ev = []; for (const [a, b] of interv[c]) { ev.push([a, 1]); ev.push([b, -1]); }
    ev.sort((p, q) => p[0] - q[0] || p[1] - q[1]);
    let cur = 0; for (const [, v] of ev) { cur += v; if (cur > CAT[CITITOR_CAT[c]].max) return null; }
  }

  // 5. exemplarele: cote pe carte (incheiate)
  const curPeCarte = {}; for (const c of CURENTE) curPeCarte[EX_CARTE[c[0]]] = (curPeCarte[EX_CARTE[c[0]]] ?? 0) + 1;
  const cotaC = {}; for (const c in TOTAL_CARTE) cotaC[c] = TOTAL_CARTE[c] - (curPeCarte[c] ?? 0);
  const ocupat = {}; // exemplar -> [[a,b]]
  for (const [e, c, b, n] of CURENTE) (ocupat[e] ??= []).push([D('2026-10-01'), D('2099-01-01')]);
  const liber = (e, a, b) => (ocupat[e] ?? []).every(([x, y]) => b < x || a > y);
  for (let pk = 1; pk <= 175; pk++) {
    const o = L[pk];
    if (o.ex) { const c = EX_CARTE[o.ex]; cotaC[c]--; if (!liber(o.ex, o.d, o.ret)) return null; (ocupat[o.ex] ??= []).push([o.d, o.ret]); }
  }
  // intai cele cu carte fixata
  const ordine = [];
  for (let pk = 1; pk <= 175; pk++) if (!L[pk].ex && L[pk].book) ordine.push(pk);
  const rest = []; for (let pk = 1; pk <= 175; pk++) if (!L[pk].ex && !L[pk].book) rest.push(pk);
  // cele mai lungi intai (mai greu de plasat)
  rest.sort((p, q) => (L[q].ret - L[q].d) - (L[p].ret - L[p].d));
  for (const pk of [...ordine, ...rest]) {
    const o = L[pk];
    let carti = o.book ? [o.book] : Object.keys(cotaC).map(Number).filter((c) => cotaC[c] > 0);
    if (!o.book) {
      // ponderat dupa cota
      const tot = carti.reduce((s, c) => s + cotaC[c], 0);
      const ord = []; const copie = [...carti];
      while (copie.length) { let r = rnd() * copie.reduce((s, c) => s + cotaC[c], 0); let i = 0; for (; i < copie.length; i++) { r -= cotaC[copie[i]]; if (r <= 0) break; } ord.push(copie.splice(Math.min(i, copie.length - 1), 1)[0]); }
      carti = ord; void tot;
    }
    let gasit = false;
    for (const c of carti) {
      if (cotaC[c] <= 0) continue;
      // BIB-0001 are istoricul fix (8.2.5): nu primeste alte imprumuturi incheiate
      const copii = shuffle(copiiCarte(c).filter((e) => e !== 1 && !(e === 3 && o.d > D('2025-12-31')) && !(e === 21 && o.d > D('2025-10-31'))
        && !(e === 16 && o.d > D('2026-07-01'))));
      for (const e of copii) if (liber(e, o.d, o.ret)) { o.ex = e; (ocupat[e] ??= []).push([o.d, o.ret]); cotaC[c]--; gasit = true; break; }
      if (gasit) break;
    }
    if (!gasit) return null;
  }

  // 6. verificari: luni distincte feb-iun 2026 (exact 2 cititori cu >= 4 luni)
  const luni = {};
  for (let pk = 1; pk <= 175; pk++) { const o = L[pk]; if (o.d >= D('2026-02-01') && o.d < D('2026-07-01')) (luni[o.cit] ??= new Set()).add(S(o.d).slice(0, 7)); }
  const fideli = Object.values(luni).filter((s) => s.size >= 4).length;
  if (fideli !== 2) return null;

  // 7. bibliotecarii
  for (let pk = 1; pk <= 175; pk++) { const o = L[pk]; if (!o.bib) { const r = rnd(); o.bib = r < 0.05 ? 1 : r < 0.40 ? 4 : r < 0.70 ? 2 : 3; } }

  // 8. penalitatile: toate intarzierile; 8 neplatite cu suma 56
  const pen = [];
  for (let pk = 1; pk <= 175; pk++) {
    const o = L[pk]; const k = CITITOR_CAT[o.cit]; const sc = o.d + CAT[k].zile;
    if (o.ret > sc) pen.push({ pk, suma: (o.ret - sc) * CAT[k].pen, em: o.ret });
  }
  if (pen.length !== 34) return null;
  const p8 = pen.find((p) => p.pk === 8), p13 = pen.find((p) => p.pk === 13), p16 = pen.find((p) => p.pk === 16);
  if (!p8 || p8.suma !== 9.5 || !p13 || p13.suma !== 7 || !p16 || p16.suma !== 7) return null;
  // alegem 6 neplatite dintre cele din 2026 (in afara celor fixe), suma 39.50
  const cand = pen.filter((p) => p.em >= D('2026-03-01') && ![8, 13, 16].includes(p.pk));
  let alese = null;
  for (let t = 0; t < 20000 && !alese; t++) {
    const s = shuffle([...cand]).slice(0, 6);
    if (s.length === 6 && Math.abs(s.reduce((a, p) => a + p.suma, 0) - 39.5) < 1e-9) alese = s;
  }
  if (!alese) return null;
  const neplatite = new Set([8, 16, ...alese.map((p) => p.pk)]);
  for (const p of pen) {
    if (p.pk === 13) p.plata = D('2025-05-23');
    else if (!neplatite.has(p.pk)) p.plata = Math.min(p.em + ri(0, 21), D('2026-11-30'));
    else p.plata = null;
  }
  return { L, pen };
}

let rez = null, incercari = 0;
while (!rez && incercari < 200000) { incercari++; rez = incearca(); }
if (!rez) { console.error('nicio solutie dupa ' + incercari + ' incercari'); process.exit(1); }
console.error(`solutie dupa ${incercari} incercari (seed ${SEED0})`);

const { L, pen } = rez;
const out = [];
out.push('-- 10. Împrumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)');
out.push('-- 175 de împrumuturi încheiate (pk 1-175), între martie 2025 și noiembrie 2026');
const p2 = (n) => String(n).padStart(2, ' ');
for (let pk = 1; pk <= 175; pk++) {
  const o = L[pk]; const sc = o.d + CAT[CITITOR_CAT[o.cit]].zile;
  out.push('INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)');
  out.push(`VALUES (${p2(o.ex)}, ${o.cit}, ${o.bib}, DATE '${S(o.d)}', DATE '${S(sc)}', DATE '${S(o.ret)}', NULL);`);
}
out.push('-- 13 împrumuturi în curs (pk 176-188), datate relativ la ziua rulării scriptului:');
for (const [e, c, b, n] of CURENTE) {
  const z = CAT[CITITOR_CAT[c]].zile;
  out.push('INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)');
  const sc = n - z; out.push(`VALUES (${p2(e)}, ${c}, ${b}, TRUNC(SYSDATE) - ${n}, TRUNC(SYSDATE) ${sc >= 0 ? "-" : "+"} ${Math.abs(sc)}, NULL, NULL);`);
}
fs.writeFileSync(process.argv[3] ?? 'imprumuturi.sql', out.join('\n') + '\n');
const op = ['-- 12. Penalități (pk_imprumut, suma, data_emitere, data_plata)', '-- 34 de penalități, câte una pentru fiecare returnare întârziată; 8 neplătite (56 de lei)'];
for (const p of pen) op.push(`INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( ${p.pk}, ${p.suma.toFixed(2)}, DATE '${S(p.em)}', ${p.plata ? `DATE '${S(p.plata)}'` : 'NULL'});`);
fs.writeFileSync(process.argv[4] ?? 'penalitati.sql', op.join('\n') + '\n');
