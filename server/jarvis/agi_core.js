'use strict';

/**
 * FUNET natural-language voice command parser — mirrors jarvis_core command_engine.py
 */

function stripJarvisPrefix(text) {
  return text.replace(/^\s*jarvis\s+/i, '').trim();
}

function normalize(text) {
  return stripJarvisPrefix(text)
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/['\u2019]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function matchesAny(normalized, patterns) {
  return patterns.some((pattern) => pattern.test(normalized));
}

function extractPublishText(original, normalized) {
  const stripped = stripJarvisPrefix(original);
  const publishPatterns = [
    /^(?:publie(?:r)?|poste(?:r)?)\s*(?::|—|-)?\s*(.+)$/i,
    /^(?:ecris|écris)\s+une\s+publication\s*(?::|—|-)?\s*(.+)$/i,
    /^mets\s+en\s+ligne\s*(?::|—|-)?\s*(.+)$/i,
  ];
  for (const pattern of publishPatterns) {
    const match = stripped.match(pattern);
    if (match) return match[1].trim();
  }
  const normalizedPatterns = [
    /^(?:publie(?:r)?|poste(?:r)?)\s+(.+)$/,
    /^ecris\s+une\s+publication\s+(.+)$/,
    /^mets\s+en\s+ligne\s+(.+)$/,
  ];
  for (const pattern of normalizedPatterns) {
    const match = normalized.match(pattern);
    if (match) return match[1].trim();
  }
  return '';
}

function extractSearchQuery(original, normalized) {
  const stripped = stripJarvisPrefix(original);
  const searchPatterns = [
    /^(?:cherch(?:e|er)|trouve(?:r)?)\s+(.+)$/i,
    /^recherche(?:r)?\s+l['\u2019]?utilisateur\s+(.+)$/i,
    /^ouvre\s+la\s+recherche\s+pour\s+(.+)$/i,
  ];
  for (const pattern of searchPatterns) {
    const match = stripped.match(pattern);
    if (match) return match[1].trim();
  }
  const normalizedPatterns = [
    /^(?:cherche(?:r)?|trouve(?:r)?)\s+(.+)$/,
    /^recherche(?:r)?\s+l\s+utilisateur\s+(.+)$/,
    /^ouvre\s+la\s+recherche\s+pour\s+(.+)$/,
  ];
  for (const pattern of normalizedPatterns) {
    const match = normalized.match(pattern);
    if (match) return match[1].trim();
  }
  return '';
}

const HOME_PATTERNS = [
  /ouvr(?:e|ir)\s+home/,
  /va\s+(?:a|à)\s+l\s*accueil/,
  /montre(?:r)?(?:\s|-)?moi\s+l\s*accueil/,
  /retourne(?:r)?\s+(?:a|à)\s+home/,
  /ouvr(?:e|ir)\s+la\s+page\s+principale/,
];

const CHAT_PATTERNS = [
  /ouvr(?:e|ir)\s+(?:le\s+)?chat/,
  /ouvr(?:e|ir)\s+mes\s+messages/,
  /va\s+dans\s+la\s+messagerie/,
  /montre(?:r)?\s+mes\s+conversations/,
];

const FLOW_PATTERNS = [
  /ouvr(?:e|ir)\s+flow/,
  /ouvr(?:e|ir)\s+les\s+videos/,
  /montre(?:r)?\s+les\s+videos\s+courtes/,
  /va\s+dans\s+flow/,
  /lance(?:r)?\s+flow/,
];

const PUBLISH_TRIGGERS = [
  /^publie(?:r)?\b/,
  /^poste(?:r)?\b/,
  /^ecris\s+une\s+publication\b/,
  /^mets\s+en\s+ligne\b/,
];

const SEARCH_TRIGGERS = [
  /^cherche(?:r)?\b/,
  /^trouve(?:r)?\b/,
  /^recherche(?:r)?\s+l\s*utilisateur\b/,
  /^ouvre\s+la\s+recherche\s+pour\b/,
];

function processJarvisCommand({ userId, text, source }) {
  void userId;
  void source;

  const normalized = normalize(text);

  if (matchesAny(normalized, PUBLISH_TRIGGERS)) {
    const message = extractPublishText(text, normalized);
    return {
      success: true,
      action: 'CREATE_POST',
      message: message
        ? 'Votre message a été publié sur FUNET.'
        : 'Que souhaitez-vous publier ?',
      payload: { text: message },
    };
  }

  if (matchesAny(normalized, SEARCH_TRIGGERS)) {
    const query = extractSearchQuery(text, normalized);
    return {
      success: true,
      action: 'SEARCH_USER',
      message: query ? `Je recherche ${query}.` : 'Qui voulez-vous chercher ?',
      payload: { query },
    };
  }

  if (matchesAny(normalized, HOME_PATTERNS)) {
    return {
      success: true,
      action: 'OPEN_HOME',
      message: "J'ouvre Home pour vous.",
      payload: {},
    };
  }

  if (matchesAny(normalized, CHAT_PATTERNS)) {
    return {
      success: true,
      action: 'OPEN_CHAT',
      message: "J'ouvre Chat.",
      payload: {},
    };
  }

  if (matchesAny(normalized, FLOW_PATTERNS)) {
    return {
      success: true,
      action: 'OPEN_FLOW',
      message: "J'ouvre Flow.",
      payload: {},
    };
  }

  return {
    success: false,
    action: 'UNKNOWN',
    message: "Je n'ai pas compris la commande.",
    payload: {},
  };
}

module.exports = { processJarvisCommand };
