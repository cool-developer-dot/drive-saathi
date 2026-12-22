import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  runTransaction,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';

const id = '0b9f7a3e-5c1d-4c55-9a51-3b0f0c9d1e2a';
let env;
let db;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-drivesaathi',
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });
  db = env.unauthenticatedContext().firestore();
});
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const good = (changes = {}) => {
  const fields = {
    type: 'idea',
    message: 'Please add a widget',
    contact: '0300 1234567',
    appVersion: '0.9.0+2',
    language: 'en',
    sentAt: serverTimestamp(),
    ...changes,
  };
  for (const key in fields) if (fields[key] === undefined) delete fields[key];
  return fields;
};
const create = (fields, at = id) => setDoc(doc(db, 'feedback', at), fields);

test('a message is accepted, in every type and language', async () => {
  let n = 0;
  for (const type of ['idea', 'problem', 'partner'])
    for (const language of ['en', 'ur', 'ar'])
      await assertSucceeds(create(good({ type, language }), `${id.slice(0, -1)}${n++}`));
});

test('the way the app sends it is accepted', () =>
  assertSucceeds(
    runTransaction(db, async (t) => t.set(doc(db, 'feedback', id), good()), {
      maxAttempts: 1,
    }),
  ));

test('the contact may be left out', () =>
  assertSucceeds(create(good({ contact: undefined }))));

test('the longest texts the form allows are accepted', async () => {
  await assertSucceeds(create(good({ message: 'م'.repeat(1000), contact: '1'.repeat(100) })));
});

for (const field of ['type', 'message', 'appVersion', 'language', 'sentAt'])
  test(`refused without ${field}`, () => assertFails(create(good({ [field]: undefined }))));

for (const [what, changes] of Object.entries({
  'an extra field': { plate: 'LEA-1234' },
  'an unknown type': { type: 'spam' },
  'an unknown language': { language: 'fr' },
  'a number as message': { message: 5 },
  'a list as message': { message: ['a'] },
  'a map as contact': { contact: { a: 1 } },
  'an empty contact': { contact: '' },
  'nothing as contact': { contact: null },
  'a number as version': { appVersion: 9 },
  'a number as type': { type: 1 },
  'an empty message': { message: '' },
  'a message of 1001 characters': { message: 'x'.repeat(1001) },
  'a contact of 101 characters': { contact: '1'.repeat(101) },
  'a version of 21 characters': { appVersion: '1'.repeat(21) },
  'a time that was made up': { sentAt: Timestamp.fromMillis(0) },
  'a text as time': { sentAt: 'now' },
}))
  test(`refused with ${what}`, () => assertFails(create(good(changes))));

test('a name for the message that the app never makes is refused', () =>
  assertFails(create(good(), 'my-own-name')));

test('the same message cannot be sent twice', async () => {
  await assertSucceeds(create(good()));
  await assertFails(create(good()));
});

test('nobody can read, list, change or delete a message', async () => {
  await assertSucceeds(create(good()));
  for (const who of [env.unauthenticatedContext(), env.authenticatedContext('someone')]) {
    const it = doc(who.firestore(), 'feedback', id);
    await assertFails(getDoc(it));
    await assertFails(getDocs(collection(who.firestore(), 'feedback')));
    await assertFails(updateDoc(it, { message: 'changed' }));
    await assertFails(deleteDoc(it));
  }
});

test('every other place is closed', async () => {
  await assertFails(setDoc(doc(db, 'other', id), good()));
  await assertFails(getDoc(doc(db, 'other', id)));
  await assertFails(setDoc(doc(db, 'feedback', id, 'replies', id), good()));
});
