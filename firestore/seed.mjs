// Loads the upcoming sample events from assets/data/events.json into Cloud
// Firestore, in a single batched write. (The file's past events only exist to
// give the offline demo some booking history.)
//
//   node seed.mjs --project <project-id> --account <google-account>
//   node seed.mjs --emulator            (Firestore emulator on 127.0.0.1:8085)
//
// Event dates in the file are relative ("in 3 days at 19:30"), so each run
// writes dates relative to today, in this computer's time zone. Re-running
// resets every event, including its place count.
//
// Against a real project the script writes as the signed in Firebase CLI
// account (`firebase login`), which as a project owner is not subject to the
// security rules. No service account key is needed.
import { execSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { parseArgs } from 'node:util';

const { values: args } = parseArgs({
  options: {
    project: { type: 'string' },
    account: { type: 'string' },
    emulator: { type: 'boolean', default: false },
  },
});

const projectId = args.emulator ? args.project ?? 'demo-gather' : args.project;
if (!projectId) {
  console.error('Pass --project <project-id>, or --emulator.');
  process.exit(1);
}

const base = args.emulator
  ? `http://127.0.0.1:8085/v1/projects/${projectId}/databases/(default)/documents`
  : `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents`;

/** An OAuth access token for the Firebase CLI account. Never printed. */
async function accessToken() {
  if (args.emulator) return 'owner';

  const store = JSON.parse(
    readFileSync(join(homedir(), '.config/configstore/firebase-tools.json'), 'utf8'),
  );
  const accounts = [
    { user: store.user, tokens: store.tokens },
    ...(store.additionalAccounts ?? []),
  ];
  const account = args.account
    ? accounts.find((a) => a.user?.email === args.account)
    : accounts[0];
  if (!account?.tokens?.refresh_token) {
    throw new Error(`No Firebase CLI login for ${args.account ?? 'the default account'}.`);
  }

  // Reuse the Firebase CLI's own OAuth client to refresh its token.
  const globalModules = execSync('npm root -g').toString().trim();
  const require = createRequire(join(globalModules, 'firebase-tools', 'package.json'));
  const api = require('./lib/api.js');

  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'refresh_token',
      refresh_token: account.tokens.refresh_token,
      client_id: api.clientId(),
      client_secret: api.clientSecret(),
    }),
  });
  if (!response.ok) throw new Error(`Token refresh failed: ${response.status}`);
  return (await response.json()).access_token;
}

/** Resolves a seed event's relative date against today. */
function startsAt(event, today) {
  const [hours, minutes] = event.startTime.split(':').map(Number);
  const date = new Date(today);
  date.setDate(date.getDate() + event.startsInDays);
  date.setHours(hours, minutes, 0, 0);
  return date;
}

function firestoreFields(event, today) {
  const string = (value) => ({ stringValue: value });
  const integer = (value) => ({ integerValue: String(value) });
  return {
    title: string(event.title),
    category: string(event.category),
    summary: string(event.summary),
    description: string(event.description),
    hostName: string(event.hostName),
    hostBio: string(event.hostBio),
    venueName: string(event.venueName),
    address: string(event.address),
    city: string(event.city),
    location: { geoPointValue: { latitude: event.latitude, longitude: event.longitude } },
    startsAt: { timestampValue: startsAt(event, today).toISOString() },
    durationMinutes: integer(event.durationMinutes),
    pricePence: integer(event.pricePence),
    capacity: integer(event.capacity),
    spotsTaken: integer(event.spotsTaken),
    featured: { booleanValue: event.featured ?? false },
  };
}

const seed = JSON.parse(
  readFileSync(new URL('../assets/data/events.json', import.meta.url), 'utf8'),
);
const today = new Date();
today.setHours(0, 0, 0, 0);

const writes = seed.events.filter((event) => event.startsInDays >= 0).map((event) => ({
  update: {
    name: `projects/${projectId}/databases/(default)/documents/events/${event.id}`,
    fields: firestoreFields(event, today),
  },
}));

const response = await fetch(`${base}:commit`, {
  method: 'POST',
  headers: {
    Authorization: `Bearer ${await accessToken()}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({ writes }),
});
if (!response.ok) {
  console.error(`Seeding failed: ${response.status} ${await response.text()}`);
  process.exit(1);
}
console.log(`Seeded ${writes.length} events into ${projectId}${args.emulator ? ' (emulator)' : ''}.`);
