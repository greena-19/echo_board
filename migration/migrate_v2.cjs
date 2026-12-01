const { initializeApp } = require("firebase-admin/app");
const {
  getFirestore,
  FieldValue,
} = require("firebase-admin/firestore");

const assert = require("node:assert/strict");

process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8081";

initializeApp({
  projectId: "echoboard-3ffee",
});

const db = getFirestore();

async function migrateMessages() {
  const snapshot = await db
    .collection("messages")
    .where("schemaVersion", "==", 1)
    .get();

  console.log(`Legacy documents found: ${snapshot.size}`);

  let migrated = 0;

  for (const document of snapshot.docs) {
    const original = await db.runTransaction(
      async (transaction) => {
        const current = await transaction.get(document.ref);
        const data = current.data();

        if (!data || data.schemaVersion !== 1) {
          return null;
        }

        if (
          typeof data.body !== "string" ||
          data.body.trim().length === 0 ||
          data.body.length > 500
        ) {
          throw new Error(`Invalid legacy data: ${document.id}`);
        }

        if (
          data.text !== undefined &&
          data.text !== data.body
        ) {
          throw new Error(`Conflicting text: ${document.id}`);
        }

        transaction.update(document.ref, {
          text: data.body,
          body: FieldValue.delete(),
          editedAt: data.editedAt ?? null,
          schemaVersion: 2,
        });

        return data;
      }
    );

    if (!original) continue;

    const updated = (await document.ref.get()).data();

    assert.equal(updated.text, original.body);
    assert.equal(updated.authorUid, original.authorUid);
    assert.equal(updated.authorName, original.authorName);
    assert.ok(updated.createdAt.isEqual(original.createdAt));
    assert.deepEqual(
      updated.editedAt,
      original.editedAt ?? null
    );
    assert.equal(updated.schemaVersion, 2);
    assert.equal(updated.body, undefined);

    migrated++;

    console.log(`Migrated: ${document.id}`);
    console.log("Version: 1 -> 2");
    console.log("Message content preserved: YES");
    console.log("Author information preserved: YES");
    console.log("Original timestamp preserved: YES");
  }

  console.log(`Total migrated: ${migrated}`);
  console.log("Migration verification: PASS");
}

migrateMessages().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});