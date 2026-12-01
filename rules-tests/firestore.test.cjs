const { test, before, after } = require("node:test");
const fs = require("node:fs");
const path = require("node:path");

const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");

const {
  doc,
  setDoc,
  getDoc,
  updateDoc,
  deleteDoc,
  serverTimestamp,
  Timestamp,
} = require("firebase/firestore");

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: "demo-echoboard-rules",
    firestore: {
      host: "127.0.0.1",
      port: 8081,
      rules: fs.readFileSync(
        path.join(__dirname, "../firestore.rules"),
        "utf8"
      ),
    },
  });

  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    await setDoc(doc(db, "users", "alice"), {
      uid: "alice",
      firstName: "Alice",
      lastName: "Test",
      role: "member",
      registrationDateTime: Timestamp.now(),
    });

    await setDoc(doc(db, "users", "bob"), {
      uid: "bob",
      firstName: "Bob",
      lastName: "Test",
      role: "member",
      registrationDateTime: Timestamp.now(),
    });

    await setDoc(doc(db, "messages", "alice-message"), {
      text: "Original test message",
      authorUid: "alice",
      authorName: "Alice Test",
      createdAt: Timestamp.now(),
      editedAt: null,
      schemaVersion: 2,
    });
  });
});

after(async () => {
  if (testEnv) {
    await testEnv.clearFirestore();
    await testEnv.cleanup();
  }
});

// Test 1: Signed-out users cannot read messages.
test("Signed-out read is denied", async () => {
  const db = testEnv.unauthenticatedContext().firestore();

  await assertFails(
    getDoc(doc(db, "messages", "alice-message"))
  );
});

// Test 2: Another user cannot edit a message.
test("Cross-user update is denied", async () => {
  const db = testEnv.authenticatedContext("bob").firestore();

  await assertFails(
    updateDoc(doc(db, "messages", "alice-message"), {
      text: "Unauthorized edit",
      editedAt: serverTimestamp(),
    })
  );
});

// Test 3: Another user cannot delete a message.
test("Cross-user delete is denied", async () => {
  const db = testEnv.authenticatedContext("bob").firestore();

  await assertFails(
    deleteDoc(doc(db, "messages", "alice-message"))
  );
});

// Test 4: Users cannot impersonate another author.
test("Forged authorUid is denied", async () => {
  const db = testEnv.authenticatedContext("bob").firestore();

  await assertFails(
    setDoc(doc(db, "messages", "forged-message"), {
      text: "Forged message",
      authorUid: "alice",
      authorName: "Alice Test",
      createdAt: serverTimestamp(),
      editedAt: null,
      schemaVersion: 2,
    })
  );
});

// Test 5: Correct author can create, read, edit and delete.
test("Correct-author CRUD is allowed", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();

  const ref = doc(db, "messages", "valid-message");

  await assertSucceeds(
    setDoc(ref, {
      text: "Valid test message",
      authorUid: "alice",
      authorName: "Alice Test",
      createdAt: serverTimestamp(),
      editedAt: null,
      schemaVersion: 2,
    })
  );

  await assertSucceeds(getDoc(ref));

  await assertSucceeds(
    updateDoc(ref, {
      text: "Updated test message",
      editedAt: serverTimestamp(),
    })
  );

  await assertSucceeds(deleteDoc(ref));
});

// Test 6: Empty messages cannot be created.
test("Empty message is denied", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();

  await assertFails(
    setDoc(doc(db, "messages", "empty-message"), {
      text: "",
      authorUid: "alice",
      authorName: "Alice Test",
      createdAt: serverTimestamp(),
      editedAt: null,
      schemaVersion: 2,
    })
  );
});