// Security rules tests for firestore.rules, run against the Firestore
// emulator: `npm test` from this folder.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

const EVENT_ID = 'evt-supper';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-gather',
    firestore: {
      // Host and port come from FIRESTORE_EMULATOR_HOST, which
      // `firebase emulators:exec` sets.
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'events', EVENT_ID), {
      title: 'Autumn harvest supper',
      pricePence: 3800,
      capacity: 10,
      spotsTaken: 8,
    });
    await setDoc(doc(db, 'bookings', 'alice-existing'), {
      userId: 'alice',
      eventId: EVENT_ID,
      tickets: 1,
      totalPence: 3800,
      paymentReference: 'test_pay_0001',
      createdAt: Timestamp.now(),
    });
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();

/// Books [tickets] places as [uid], writing the booking and the place count
/// together as the app does. [overrides] tweak the booking fields and
/// [increase] the place count change.
function book(db, uid, { tickets = 2, overrides = {}, increase } = {}) {
  const batch = writeBatch(db);
  const bookingRef = doc(db, 'bookings', `${uid}-new`);
  batch.set(bookingRef, {
    userId: uid,
    eventId: EVENT_ID,
    tickets,
    totalPence: 3800 * tickets,
    paymentReference: 'test_pay_0002',
    createdAt: serverTimestamp(),
    ...overrides,
  });
  batch.update(doc(db, 'events', EVENT_ID), {
    spotsTaken: 8 + (increase ?? tickets),
    lastBookingId: bookingRef.id,
  });
  return batch.commit();
}

describe('events', () => {
  test('signed out visitors cannot read events', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'events', EVENT_ID)));
  });

  test('signed in members can read events', async () => {
    await assertSucceeds(getDoc(doc(as('alice'), 'events', EVENT_ID)));
  });

  test('members cannot edit event details', async () => {
    await assertFails(updateDoc(doc(as('alice'), 'events', EVENT_ID), { title: 'Free food' }));
  });

  test('members cannot bump the place count without a booking', async () => {
    await assertFails(
      updateDoc(doc(as('alice'), 'events', EVENT_ID), {
        spotsTaken: 9,
        lastBookingId: 'made-up',
      }),
    );
  });

  test('members cannot create or delete events', async () => {
    await assertFails(setDoc(doc(as('alice'), 'events', 'new'), { title: 'Mine' }));
    await assertFails(deleteDoc(doc(as('alice'), 'events', EVENT_ID)));
  });
});

describe('bookings', () => {
  test('a member can book places with the matching reservation', async () => {
    await assertSucceeds(book(as('bob'), 'bob'));
  });

  test('a booking without the place reservation is refused', async () => {
    await assertFails(
      setDoc(doc(as('bob'), 'bookings', 'bob-new'), {
        userId: 'bob',
        eventId: EVENT_ID,
        tickets: 1,
        totalPence: 3800,
        paymentReference: 'x',
        createdAt: serverTimestamp(),
      }),
    );
  });

  test('tickets must be between 1 and 4', async () => {
    await assertFails(book(as('bob'), 'bob', { tickets: 0 }));
    await assertFails(book(as('bob'), 'bob', { tickets: 5, increase: 2 }));
  });

  test('places cannot exceed capacity', async () => {
    await assertFails(book(as('bob'), 'bob', { tickets: 3 }));
  });

  test('the place count must rise by exactly the tickets booked', async () => {
    await assertFails(book(as('bob'), 'bob', { tickets: 2, increase: 1 }));
  });

  test('a member cannot book on behalf of someone else', async () => {
    await assertFails(book(as('bob'), 'bob', { overrides: { userId: 'alice' } }));
  });

  test('the total must match the event price', async () => {
    await assertFails(book(as('bob'), 'bob', { overrides: { totalPence: 1 } }));
  });

  test('fields are validated', async () => {
    await assertFails(book(as('bob'), 'bob', { overrides: { eventId: 42 } }));
    await assertFails(book(as('bob'), 'bob', { overrides: { createdAt: Timestamp.fromMillis(0) } }));
    await assertFails(book(as('bob'), 'bob', { overrides: { admin: true } }));
  });

  test('only the owner can read a booking', async () => {
    await assertSucceeds(getDoc(doc(as('alice'), 'bookings', 'alice-existing')));
    await assertFails(getDoc(doc(as('bob'), 'bookings', 'alice-existing')));
    await assertFails(
      getDoc(doc(env.unauthenticatedContext().firestore(), 'bookings', 'alice-existing')),
    );
  });

  test('bookings cannot be edited or deleted from the app', async () => {
    const db = as('alice');
    await assertFails(updateDoc(doc(db, 'bookings', 'alice-existing'), { tickets: 4 }));
    await assertFails(deleteDoc(doc(db, 'bookings', 'alice-existing')));
  });
});
