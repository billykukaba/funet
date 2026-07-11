'use strict';

const express = require('express');
const cors = require('cors');
const { processJarvisCommand } = require('./jarvis/agi_core');

const app = express();
const PORT = process.env.PORT || 3847;

app.use(cors());
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ ok: true, service: 'funet-jarvis' });
});

app.post('/jarvis/command', (req, res) => {
  const { userId, text, source } = req.body || {};

  if (!userId || typeof text !== 'string') {
    return res.status(400).json({
      success: false,
      action: 'UNKNOWN',
      message: 'Requête invalide : userId et text sont requis.',
      payload: {},
    });
  }

  const result = processJarvisCommand({ userId, text, source });
  return res.json(result);
});

app.listen(PORT, () => {
  console.log(`FUNET Jarvis server listening on http://localhost:${PORT}`);
});
