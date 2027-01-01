import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

export const joinCommunity = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const communityId = request.data?.communityId;

  if (!communityId || typeof communityId !== "string" || communityId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid communityId is required.");
  }

  const communityRef = db.collection("communities").doc(communityId);
  const memberRef = communityRef.collection("members").doc(uid);

  try {
    const result = await db.runTransaction(async (transaction) => {
      const communityDoc = await transaction.get(communityRef);
      if (!communityDoc.exists) {
        throw new HttpsError("not-found", "Community not found.");
      }

      const memberDoc = await transaction.get(memberRef);
      let fansCount = communityDoc.data()?.fansCount || 0;

      if (!memberDoc.exists) {
        transaction.set(memberRef, {
          userId: uid,
          joinedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        fansCount += 1;
        transaction.update(communityRef, { fansCount });
      }

      return { isJoined: true, fansCount };
    });

    return {
      success: true,
      isJoined: result.isJoined,
      fansCount: result.fansCount,
    };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to join community.");
  }
});

export const leaveCommunity = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const communityId = request.data?.communityId;

  if (!communityId || typeof communityId !== "string" || communityId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid communityId is required.");
  }

  const communityRef = db.collection("communities").doc(communityId);
  const memberRef = communityRef.collection("members").doc(uid);

  try {
    const result = await db.runTransaction(async (transaction) => {
      const communityDoc = await transaction.get(communityRef);
      if (!communityDoc.exists) {
        throw new HttpsError("not-found", "Community not found.");
      }

      const memberDoc = await transaction.get(memberRef);
      let fansCount = communityDoc.data()?.fansCount || 0;

      if (memberDoc.exists) {
        transaction.delete(memberRef);
        fansCount = fansCount > 0 ? fansCount - 1 : 0;
        transaction.update(communityRef, { fansCount });
      }

      return { isJoined: false, fansCount };
    });

    return {
      success: true,
      isJoined: result.isJoined,
      fansCount: result.fansCount,
    };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to leave community.");
  }
});

export const toggleDiscussionLike = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const discussionId = request.data?.discussionId;
  const like = request.data?.like;

  if (!discussionId || typeof discussionId !== "string" || discussionId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid discussionId is required.");
  }
  if (typeof like !== "boolean") {
    throw new HttpsError("invalid-argument", "A boolean 'like' parameter is required.");
  }

  const discussionRef = db.collection("discussions").doc(discussionId);
  const likeRef = discussionRef.collection("likes").doc(uid);

  try {
    const result = await db.runTransaction(async (transaction) => {
      const discussionDoc = await transaction.get(discussionRef);
      if (!discussionDoc.exists) {
        throw new HttpsError("not-found", "Discussion not found.");
      }

      const likeDoc = await transaction.get(likeRef);
      let likesCount = discussionDoc.data()?.likesCount || 0;
      const isCurrentlyLiked = likeDoc.exists;

      if (like && !isCurrentlyLiked) {
        transaction.set(likeRef, {
          userId: uid,
          likedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        likesCount += 1;
        transaction.update(discussionRef, { likesCount });
      } else if (!like && isCurrentlyLiked) {
        transaction.delete(likeRef);
        likesCount = likesCount > 0 ? likesCount - 1 : 0;
        transaction.update(discussionRef, { likesCount });
      }

      return { isLiked: like, likesCount };
    });

    return {
      success: true,
      isLiked: result.isLiked,
      likesCount: result.likesCount,
    };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to toggle discussion like.");
  }
});

export const toggleReplyLike = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const discussionId = request.data?.discussionId;
  const replyId = request.data?.replyId;
  const like = request.data?.like;

  if (!discussionId || typeof discussionId !== "string" || discussionId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid discussionId is required.");
  }
  if (!replyId || typeof replyId !== "string" || replyId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid replyId is required.");
  }
  if (typeof like !== "boolean") {
    throw new HttpsError("invalid-argument", "A boolean 'like' parameter is required.");
  }

  const discussionRef = db.collection("discussions").doc(discussionId);
  const replyRef = discussionRef.collection("replies").doc(replyId);
  const likeRef = replyRef.collection("likes").doc(uid);

  try {
    const result = await db.runTransaction(async (transaction) => {
      const discussionDoc = await transaction.get(discussionRef);
      if (!discussionDoc.exists) {
        throw new HttpsError("not-found", "Discussion not found.");
      }

      const replyDoc = await transaction.get(replyRef);
      if (!replyDoc.exists) {
        throw new HttpsError("not-found", "Reply not found.");
      }

      const likeDoc = await transaction.get(likeRef);
      let likesCount = replyDoc.data()?.likesCount || 0;
      const isCurrentlyLiked = likeDoc.exists;

      if (like && !isCurrentlyLiked) {
        transaction.set(likeRef, {
          userId: uid,
          likedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        likesCount += 1;
        transaction.update(replyRef, { likesCount });
      } else if (!like && isCurrentlyLiked) {
        transaction.delete(likeRef);
        likesCount = likesCount > 0 ? likesCount - 1 : 0;
        transaction.update(replyRef, { likesCount });
      }

      return { isLiked: like, likesCount };
    });

    return {
      success: true,
      isLiked: result.isLiked,
      likesCount: result.likesCount,
    };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to toggle reply like.");
  }
});

export const addReply = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const { discussionId, replyId, content, parentReplyId } = request.data || {};

  if (!discussionId || typeof discussionId !== "string" || discussionId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid discussionId is required.");
  }
  if (!replyId || typeof replyId !== "string" || replyId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid replyId is required.");
  }
  if (!content || typeof content !== "string" || content.trim() === "") {
    throw new HttpsError("invalid-argument", "Reply content is required.");
  }

  const discussionRef = db.collection("discussions").doc(discussionId);
  const replyRef = discussionRef.collection("replies").doc(replyId);
  const participantRef = discussionRef.collection("participants").doc(uid);
  const userRef = db.collection("users").doc(uid);

  try {
    const userDoc = await userRef.get();
    let username = "VIVA User";
    let userProfileImage = "";
    if (userDoc.exists) {
      const uData = userDoc.data();
      username = uData?.displayName?.trim() || uData?.username?.trim() || "VIVA User";
      userProfileImage = uData?.photoUrl?.trim() || uData?.avatarUrl?.trim() || "";
    }

    const result = await db.runTransaction(async (transaction) => {
      const discussionDoc = await transaction.get(discussionRef);
      if (!discussionDoc.exists) {
        throw new HttpsError("not-found", "Discussion not found.");
      }
      const dData = discussionDoc.data()!;
      if (dData.isLocked === true) {
        throw new HttpsError("failed-precondition", "Discussion is locked and cannot accept new replies.");
      }

      const existingReplyDoc = await transaction.get(replyRef);
      if (existingReplyDoc.exists) {
        return { isNew: false, reply: existingReplyDoc.data() };
      }

      if (parentReplyId) {
        const parentRef = discussionRef.collection("replies").doc(parentReplyId);
        const parentDoc = await transaction.get(parentRef);
        if (!parentDoc.exists) {
          throw new HttpsError("not-found", "Parent reply not found.");
        }
      }

      const participantDoc = await transaction.get(participantRef);
      const isNewParticipant = !participantDoc.exists;
      const currentReplies = dData.repliesCount || 0;
      const currentParticipants = dData.participantsCount || 1;
      const currentParticipantReplyCount = participantDoc.exists ? (participantDoc.data()?.replyCount || 0) : 0;
      const isAuthor = dData.userId === uid;

      const now = admin.firestore.FieldValue.serverTimestamp();
      const replyData = {
        replyId,
        discussionId,
        userId: uid,
        username,
        userProfileImage,
        timeAgo: "Just now",
        content: content.trim(),
        parentReplyId: parentReplyId || null,
        createdAt: now,
        likesCount: 0,
        nestedReplies: [],
      };

      transaction.set(replyRef, replyData);

      transaction.set(participantRef, {
        userId: uid,
        replyCount: currentParticipantReplyCount + 1,
        isAuthor,
        participatedAt: participantDoc.exists ? participantDoc.data()?.participatedAt || now : now,
      }, { merge: true });

      const updates: any = {
        repliesCount: currentReplies + 1,
      };

      if (isNewParticipant) {
        updates.participantsCount = currentParticipants + 1;
      }

      transaction.update(discussionRef, updates);

      return { isNew: true, reply: replyData };
    });

    return {
      success: true,
      reply: result.reply,
    };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to add reply.");
  }
});

async function collectReplyDescendants(
  repliesColl: admin.firestore.CollectionReference,
  parentId: string
): Promise<admin.firestore.DocumentReference[]> {
  const childrenSnap = await repliesColl.where("parentReplyId", "==", parentId).get();
  const list: admin.firestore.DocumentReference[] = [];
  for (const childDoc of childrenSnap.docs) {
    list.push(childDoc.ref);
    const grandChildren = await collectReplyDescendants(repliesColl, childDoc.id);
    list.push(...grandChildren);
  }
  return list;
}

async function deleteQueryInBatches(
  query: admin.firestore.Query,
  batchSize = 400
): Promise<void> {
  while (true) {
    const snapshot = await query.limit(batchSize).get();
    if (snapshot.empty) {
      break;
    }
    const batch = db.batch();
    for (const doc of snapshot.docs) {
      batch.delete(doc.ref);
    }
    await batch.commit();
    if (snapshot.docs.length < batchSize) {
      break;
    }
  }
}

async function deleteSubcollection(
  colRef: admin.firestore.CollectionReference,
  batchSize = 400
): Promise<void> {
  await deleteQueryInBatches(colRef, batchSize);
}

export const deleteReply = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const { discussionId, replyId } = request.data || {};

  if (!discussionId || typeof discussionId !== "string" || discussionId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid discussionId is required.");
  }
  if (!replyId || typeof replyId !== "string" || replyId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid replyId is required.");
  }

  const discussionRef = db.collection("discussions").doc(discussionId);
  const repliesColl = discussionRef.collection("replies");
  const replyRef = repliesColl.doc(replyId);

  try {
    const discussionDoc = await discussionRef.get();
    if (!discussionDoc.exists) {
      throw new HttpsError("not-found", "Discussion not found.");
    }

    const replyDoc = await replyRef.get();
    if (!replyDoc.exists) {
      return { success: true };
    }

    const dData = discussionDoc.data()!;
    const rData = replyDoc.data()!;
    const replyAuthorId = rData.userId;
    const discussionAuthorId = dData.userId;

    if (uid !== replyAuthorId && uid !== discussionAuthorId) {
      throw new HttpsError("permission-denied", "You can only delete your own replies or replies on your discussion.");
    }

    const opId = `del_reply_${replyId}`;
    const opRef = db.collection("deletion_operations").doc(opId);
    const opDoc = await opRef.get();

    let allReplyRefs: admin.firestore.DocumentReference[] = [];
    if (!opDoc.exists) {
      const descendantRefs = await collectReplyDescendants(repliesColl, replyId);
      allReplyRefs = [replyRef, ...descendantRefs];

      await opRef.set({
        operationId: opId,
        discussionId,
        targetReplyId: replyId,
        totalRepliesToRemove: allReplyRefs.length,
        status: "deleting",
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } else {
      const descendantRefs = await collectReplyDescendants(repliesColl, replyId);
      allReplyRefs = [replyRef, ...descendantRefs];
    }

    const totalDeletedCount = allReplyRefs.length;

    for (const ref of allReplyRefs) {
      await deleteSubcollection(ref.collection("likes"));
    }

    for (let i = 0; i < allReplyRefs.length; i += 400) {
      const chunk = allReplyRefs.slice(i, i + 400);
      const batch = db.batch();
      for (const ref of chunk) {
        batch.delete(ref);
      }
      await batch.commit();
    }

    await db.runTransaction(async (transaction) => {
      const freshDiscSnap = await transaction.get(discussionRef);
      if (!freshDiscSnap.exists) {
        return;
      }
      const discData = freshDiscSnap.data()!;
      const currentReplies = discData.repliesCount || 0;
      const currentParticipants = discData.participantsCount || 1;

      const updates: any = {
        repliesCount: currentReplies >= totalDeletedCount ? currentReplies - totalDeletedCount : 0,
      };

      const participantRef = discussionRef.collection("participants").doc(replyAuthorId);
      const participantSnap = await transaction.get(participantRef);

      if (participantSnap.exists) {
        const pData = participantSnap.data()!;
        const currentReplyCount = pData.replyCount || 1;
        const newReplyCount = currentReplyCount > totalDeletedCount ? currentReplyCount - totalDeletedCount : 0;
        const isAuthor = pData.isAuthor || (replyAuthorId === discussionAuthorId);

        if (newReplyCount <= 0 && !isAuthor) {
          transaction.delete(participantRef);
          updates.participantsCount = currentParticipants > 0 ? currentParticipants - 1 : 0;
        } else {
          transaction.update(participantRef, { replyCount: newReplyCount });
        }
      }

      transaction.update(discussionRef, updates);
    });

    await opRef.set({
      status: "completed",
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });
    await opRef.delete();

    return { success: true };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to delete reply.");
  }
});

export const deleteDiscussion = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated.");
  }

  const uid = request.auth.uid;
  const discussionId = request.data?.discussionId;

  if (!discussionId || typeof discussionId !== "string" || discussionId.trim() === "") {
    throw new HttpsError("invalid-argument", "A valid discussionId is required.");
  }

  const discussionRef = db.collection("discussions").doc(discussionId);

  try {
    const discussionDoc = await discussionRef.get();
    if (!discussionDoc.exists) {
      return { success: true }; // Idempotent: already deleted
    }

    const dData = discussionDoc.data()!;
    const ownerId = dData.userId;
    const isAdmin = request.auth.token?.admin === true;

    if (uid !== ownerId && !isAdmin) {
      throw new HttpsError("permission-denied", "You can only delete your own discussions.");
    }

    const opId = `del_disc_${discussionId}`;
    const opRef = db.collection("deletion_operations").doc(opId);
    const opDoc = await opRef.get();

    // 1. Lock discussion against new replies/reactions
    await discussionRef.update({ isLocked: true, operationId: opId });

    const repliesColl = discussionRef.collection("replies");
    let allReplyRefs: admin.firestore.DocumentReference[] = [];

    if (!opDoc.exists) {
      const topRepliesSnap = await repliesColl.get();
      for (const rDoc of topRepliesSnap.docs) {
        allReplyRefs.push(rDoc.ref);
        const descendants = await collectReplyDescendants(repliesColl, rDoc.id);
        allReplyRefs.push(...descendants);
      }

      await opRef.set({
        operationId: opId,
        discussionId,
        totalRepliesToRemove: allReplyRefs.length,
        status: "deleting",
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      const manifestColl = opRef.collection("manifest_items");
      for (let i = 0; i < allReplyRefs.length; i += 400) {
        const chunk = allReplyRefs.slice(i, i + 400);
        const batch = db.batch();
        for (const ref of chunk) {
          const mRef = manifestColl.doc(ref.id);
          batch.set(mRef, { replyId: ref.id, path: ref.path, deleted: false });
        }
        await batch.commit();
      }
    } else {
      const manifestSnap = await opRef.collection("manifest_items").where("deleted", "==", false).get();
      allReplyRefs = manifestSnap.docs.map((mDoc) => repliesColl.doc(mDoc.data().replyId));
    }

    // 2. Clean up subcollections: likes, bookmarks, participants
    await deleteSubcollection(discussionRef.collection("likes"));
    await deleteSubcollection(discussionRef.collection("bookmarks"));
    await deleteSubcollection(discussionRef.collection("participants"));

    // 3. Clean up reply likes and delete reply docs in batches of 400
    for (const ref of allReplyRefs) {
      await deleteSubcollection(ref.collection("likes"));
    }

    for (let i = 0; i < allReplyRefs.length; i += 400) {
      const chunk = allReplyRefs.slice(i, i + 400);
      const batch = db.batch();
      for (const ref of chunk) {
        batch.delete(ref);
        if (opDoc.exists) {
          batch.update(opRef.collection("manifest_items").doc(ref.id), { deleted: true });
        }
      }
      await batch.commit();
    }

    // 4. Finally delete parent discussion document and clean up op record
    await discussionRef.delete();
    await opRef.set({ status: "completed" }, { merge: true });
    await opRef.delete();

    return { success: true };
  } catch (error: any) {
    if (error instanceof HttpsError) {
      throw error;
    }
    throw new HttpsError("internal", error.message || "Failed to delete discussion.");
  }
});
