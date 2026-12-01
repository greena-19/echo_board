const { initializeApp } = require("firebase-admin/app");
const {
  getFirestore,
  Timestamp,
} = require("firebase-admin/firestore");

process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8081";

initializeApp({
  projectId: "echoboard-3ffee",
});

const db = getFirestore();

async function seedLegacyMessages() {
  const messages = [
    {
      id: "legacy-message-001",
      body: "Welcome to the original EchoBoard!",
      authorUid: "legacy-user-001",
      authorName: "Legacy User",
      createdAt: Timestamp.fromDate(
        new Date("2026-11-20T10:00:00Z")
      ),
      schemaVersion: 1,
    },
    {
      id: "legacy-message-002",
      body: "This message was created using version one.",
      authorUid: "legacy-user-002",
      authorName: "Old Member",
      createdAt: Timestamp.fromDate(
        new Date("2026-11-21T12:00:00Z")
      ),
      schemaVersion: 1,
    },
  ];

  for (const message of messages) {
    const { id, ...data } = message;
    const ref = db.collection("messages").doc(id);

    if ((await ref.get()).exists) {
      console.log(`Skipped existing document: ${id}`);
      continue;
    }

    await ref.create(data);

    console.log(`Created: ${id}`);
    console.log(data);
  }

  console.log("Legacy v1 seeding completed.");
}

seedLegacyMessages().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});