#!/usr/bin/env bash
# Build step per Cloudflare Pages: genera editor/firebase-config.js dalle env vars.
# Su GitHub Actions lo stesso file viene creato da .github/workflows/deploy.yml.
# Le variabili vanno impostate nel progetto Pages (Settings > Environment variables),
# con gli stessi nomi dei secret GitHub.
set -euo pipefail

node - <<'EOF'
const fs = require('fs');

const c = {
  apiKey:            process.env.FIREBASE_API_KEY || '',
  authDomain:        process.env.FIREBASE_AUTH_DOMAIN || '',
  projectId:         process.env.FIREBASE_PROJECT_ID || '',
  storageBucket:     process.env.FIREBASE_STORAGE_BUCKET || '',
  messagingSenderId: process.env.FIREBASE_MESSAGING_SENDER_ID || '',
  appId:             process.env.FIREBASE_APP_ID || '',
  measurementId:     process.env.FIREBASE_MEASUREMENT_ID || '',
  databaseURL:       process.env.FIREBASE_DATABASE_URL || ''
};

const out = 'editor/firebase-config.js';
fs.writeFileSync(out, 'var firebaseConfig = ' + JSON.stringify(c, null, 2) + ';\n');

const missing = Object.keys(c).filter((k) => !c[k]);
console.log(`${out} generato (${fs.statSync(out).size} byte)`);
if (missing.length) {
  console.warn('ATTENZIONE - variabili non impostate: ' + missing.join(', '));
}
EOF
