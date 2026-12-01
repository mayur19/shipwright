// Firestore Security Rules tests. Run on the emulator only:
//   npx firebase-tools emulators:exec --only firestore --project demo-test "node --test"
// Dev dependencies: firebase, @firebase/rules-unit-testing
// Example collection: /notes/{noteId} with an `ownerId` field. Replace with your own
// collections and add one block per collection that holds user data.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

const PROJECT_ID = 'demo-test';
const RULES_PATH = new URL('../firestore.rules', import.meta.url);

if (!PROJECT_ID.startsWith('demo-')) {
  throw new Error('Rules tests must use a demo- project ID so they can never reach a real project.');
}

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: { rules: readFileSync(RULES_PATH, 'utf8') },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'notes/alice-note'), {
      ownerId: 'alice',
      body: 'hello',
    });
  });
});

after(async () => {
  await testEnv.cleanup();
});

describe('notes', () => {
  test('owner can read their note', async () => {
    const alice = testEnv.authenticatedContext('alice').firestore();
    await assertSucceeds(getDoc(doc(alice, 'notes/alice-note')));
  });

  test('another user cannot read it', async () => {
    const bob = testEnv.authenticatedContext('bob').firestore();
    await assertFails(getDoc(doc(bob, 'notes/alice-note')));
  });

  test('signed-out user cannot read it', async () => {
    const anon = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(anon, 'notes/alice-note')));
  });

  test('a user cannot create a note owned by someone else', async () => {
    const bob = testEnv.authenticatedContext('bob').firestore();
    await assertFails(setDoc(doc(bob, 'notes/fake'), { ownerId: 'alice', body: 'x' }));
  });

  test('owner cannot transfer ownership', async () => {
    const alice = testEnv.authenticatedContext('alice').firestore();
    await assertFails(updateDoc(doc(alice, 'notes/alice-note'), { ownerId: 'bob' }));
  });
});
