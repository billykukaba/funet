'use strict';

const assert = require('assert');
const { processJarvisCommand, ACTIONS } = require('../jarvis/agi_core');

const userId = 'u_test';

const cases = [
  {
    text: 'Jarvis ouvre Home',
    action: ACTIONS.OPEN_HOME,
  },
  {
    text: 'Jarvis ouvre Chat',
    action: ACTIONS.OPEN_CHAT,
  },
  {
    text: 'Jarvis ouvre Flow',
    action: ACTIONS.OPEN_FLOW,
  },
  {
    text: 'Jarvis publie : Bonjour FUNET',
    action: ACTIONS.CREATE_POST,
    payload: { text: 'Bonjour FUNET' },
  },
  {
    text: 'Jarvis cherche Billy',
    action: ACTIONS.SEARCH_USER,
    payload: { query: 'Billy' },
  },
];

for (const testCase of cases) {
  const result = processJarvisCommand({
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

console.log('All Jarvis AGI Core tests passed.');
