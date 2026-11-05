'use strict';

const assert = require('assert');
const { processOmniCommand, ACTIONS } = require('../omni/agi_core');

const userId = 'u_test';

const cases = [
  {
    text: 'Omni ouvre Home',
    action: ACTIONS.OPEN_HOME,
  },
  {
    text: 'Omni ouvre Chat',
    action: ACTIONS.OPEN_CHAT,
  },
  {
    text: 'Omni ouvre Flow',
    action: ACTIONS.OPEN_FLOW,
  },
  {
    text: 'Omni publie : Bonjour FUNET',
    action: ACTIONS.CREATE_POST,
    payload: { text: 'Bonjour FUNET' },
  },
  {
    text: 'Omni cherche Billy',
    action: ACTIONS.SEARCH_USER,
    payload: { query: 'Billy' },
  },
];

for (const testCase of cases) {
  const result = processOmniCommand({
    userId,
    text: testCase.text,
    source: 'funet_voice',
  });
  assert.strictEqual(result.success, true, testCase.text);
  assert.strictEqual(result.action, testCase.action, testCase.text);
  if (testCase.payload?.text) {
    assert.strictEqual(
      result.payload.text,
      testCase.payload.text,
      `${testCase.text} payload.text`,
    );
  }
  if (testCase.payload?.query) {
    assert.strictEqual(
      result.payload.query,
      testCase.payload.query,
      `${testCase.text} payload.query`,
    );
  }
}

console.log('All Omni AGI Core tests passed.');
