import { initializeApp } from "firebase-admin/app";
import { getDatabase } from "firebase-admin/database";
import { onDocumentWritten } from "firebase-functions/v2/firestore";

initializeApp();

// Copies each friendship into the Realtime Database, so its rules
// know who may see whose online status.
export const syncFriendship = onDocumentWritten(
  { document: "friendships/{pairId}", region: "asia-south1" },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    const members: string[] | undefined = (after ?? before)?.members;
    if (!members || members.length !== 2) return;

    const [a, b] = members;
    const value = after ? true : null; // null removes the entry on unfriend
    await getDatabase().ref().update({
      [`friends/${a}/${b}`]: value,
      [`friends/${b}/${a}`]: value,
    });
  }
);