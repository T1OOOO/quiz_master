import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { decks, matches } from './practice.js';

const { inventory } = JSON.parse(readFileSync(new URL('../../web/assets/anatomy/catalog.json', import.meta.url)));
for (const layers of Object.values(inventory)) {
  for (const [layer, deck] of Object.entries(decks)) {
    assert.ok(new Set(deck.map(([, ru]) => ru)).size >= 50);
    assert.equal(new Set(deck.map(([, , en]) => en)).size, deck.length);
    for (const [name] of deck) {
      assert.ok(layers[layer].some(mesh => matches(name, mesh)), name);
    }
  }
}
assert.ok(matches('lung', 'lung_l'));
assert.ok(matches('lung', 'lung_r'));
assert.ok(matches('femur', 'femur_r'));
assert.ok(!matches('skull', 'mandible'));
assert.ok(!matches('lung', 'bronchi'));
