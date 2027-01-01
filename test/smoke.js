#!/usr/bin/env node
// BARLOWGEN smoke test — loads barlowgen.html in headless Chromium, presses
// play, randomizes, toggles the keyboard and switches voice tabs. Fails (exit 1)
// on any uncaught page error, console.error, or duplicate element id.
//
// Run:      node test/smoke.js
// Requires: Playwright, in the project folder or one above it (node_modules/ is ignored):
//           npm install --no-save playwright@1 && npx playwright install chromium
// CI:       .github/workflows/smoke.yml runs it on every pull request and on main
// Note:     checks that nothing throws — it cannot judge the sound.

const path = require('path');
const { chromium } = require('playwright');

const FILE = 'file://' + path.resolve(__dirname, '..', 'barlowgen.html');

(async () => {
  const browser = await chromium.launch({
    args: ['--autoplay-policy=no-user-gesture-required'],
  });
  const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
  const problems = [];
  page.on('pageerror', e => problems.push('page error: ' + e.message));
  page.on('console', m => {
    // Network failures (e.g. web font while offline) are not instrument bugs.
    if (m.type() === 'error' && !/Failed to load resource|net::ERR/.test(m.text())) {
      problems.push('console.error: ' + m.text());
    }
  });

  await page.goto(FILE);
  await page.waitForTimeout(500);

  // Barlow's printed values: pulse ranks (the last is 2+(3+2) by fission, printed 15 0 14 1 9 13 3), harmonicity of 2:3 and 4:5, metric coherence of
  // 2×2×2 with itself and with 2×2×3
  const maths = await page.evaluate(() => [[5], [7], [3, 2], [2, 5], [[2, 3]], [[3, 2, 2]], [[2, 3, 2]], [[2, [3, 2]]]].map(s => barlowIndis(s).join(' '))
    .concat([absHarm(2, 3).toFixed(3), absHarm(4, 5).toFixed(3), metricCoherence([2, 2, 2], [2, 2, 2]).toFixed(5), metricCoherence([2, 2, 2], [2, 2, 3]).toFixed(5)]).join(' | '));
  if (maths !== '4 0 3 1 2 | 6 0 4 2 5 1 3 | 5 0 3 1 4 2 | 9 0 6 2 4 8 1 7 3 5 | 4 0 3 1 2 | 6 0 3 4 1 5 2 | 6 0 4 1 3 5 2 | 6 0 5 1 3 4 2 | 0.273 | 0.119 | 0.46382 | 0.24638') {
    problems.push('Barlow mathematics differ from the printed values: ' + maths);
  }

  await page.click('#play-btn');                 // start
  await page.waitForTimeout(2000);
  for (let i = 0; i < 5; i++) {                  // master randomize ×5
    await page.keyboard.press('r');
    await page.waitForTimeout(600);
    const blank = await page.evaluate(() =>
      ['scale', 'tonic', 'wave'].filter(id => !document.getElementById(id).value));
    if (blank.length) problems.push('randomize left a dropdown blank: ' + blank.join(', '));
  }
  await page.click('#kb-toggle');                // keyboard overlay on
  await page.waitForTimeout(1000);
  const kb = await page.evaluate(() => {
    const r = document.getElementById('kb-cv').getBoundingClientRect();
    const sb = document.getElementById('status-bar').getBoundingClientRect();
    const st = document.getElementById('state-bar').getBoundingClientRect();
    const pn = document.getElementById('panel').getBoundingClientRect();
    return { top: r.top, bottom: r.bottom, right: r.right, h: r.height,
             statusBottom: sb.bottom, stateTop: st.top, panelLeft: pn.left };
  });
  if (kb.h < 10 || kb.top < kb.statusBottom || kb.bottom > kb.stateTop + 0.5 || kb.right > kb.panelLeft + 0.5) {
    problems.push('keyboard overlay is misplaced or covered: ' + JSON.stringify(kb));
  }
  await page.click('#kb-toggle');                // ...and off again
  for (const v of ['m', '1', '2', '3', '0']) {         // every tab shows exactly its own panel
    await page.click('.vtab[data-voice="' + v + '"]');
    const shown = await page.evaluate(() => [...document.querySelectorAll('.voice-panel')]
      .filter(e => e.style.display !== 'none').map(e => e.dataset.vpanel).join(','));
    if (shown !== v) problems.push('tab ' + v + ' shows panel(s): ' + shown);
  }
  await page.click('#play-btn');                 // stop
  await page.waitForTimeout(300);

  const dupIds = await page.evaluate(() => {
    const n = {};
    document.querySelectorAll('[id]').forEach(e => { n[e.id] = (n[e.id] || 0) + 1; });
    return Object.keys(n).filter(k => n[k] > 1);
  });
  if (dupIds.length) problems.push('duplicate ids: ' + dupIds.join(', '));

  const pulses = await page.evaluate(() =>
    typeof state !== 'undefined' && state && Array.isArray(state.notes) ? state.notes.length : -1);
  if (pulses === 0) problems.push('state.notes is empty after randomize');

  // Phone portrait: panel starts closed, ☰ opens it, nothing sticks out.
  const phone = await browser.newPage({ viewport: { width: 390, height: 664 } });
  await phone.goto(FILE);
  await phone.waitForTimeout(300);
  const ph = await phone.evaluate(() => {
    const out = [...document.querySelectorAll('#status-bar button, #state-bar > button')]
      .filter(e => e.getBoundingClientRect().width > 0 && e.getBoundingClientRect().right > innerWidth + 0.5)
      .map(e => e.id);
    const lastSlot = [...document.querySelectorAll('.pslot')].pop();
    return { out, panelShown: document.getElementById('panel').offsetWidth > 0,
             slotBottom: lastSlot ? lastSlot.getBoundingClientRect().bottom : 0, h: innerHeight };
  });
  if (ph.panelShown) problems.push('phone: panel should start closed');
  if (ph.out.length) problems.push('phone: buttons off screen: ' + ph.out.join(', '));
  if (ph.slotBottom > ph.h + 0.5) problems.push('phone: preset slots wrap below the screen');
  await phone.click('#panel-toggle');
  if (!(await phone.evaluate(() => document.getElementById('panel').offsetWidth > 0))) {
    problems.push('phone: panel toggle does not open the panel');
  }

  await browser.close();

  if (problems.length) {
    console.error('SMOKE TEST FAILED');
    [...new Set(problems)].forEach(p => console.error('  - ' + p));
    process.exit(1);
  }
  console.log('smoke test passed');
})().catch(e => { console.error('SMOKE TEST CRASHED:', e.message); process.exit(1); });
