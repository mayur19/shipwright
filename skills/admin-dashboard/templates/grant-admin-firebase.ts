// Grants (or revokes) the `admin` custom claim for one user in ONE Firebase project.
// The USER runs this with their own credentials; agents never hold prod admin access.
//
//   gcloud auth application-default login
//   GOOGLE_CLOUD_PROJECT=<project-id> npx tsx scripts/grant-admin-firebase.ts <email> [--revoke]
//
// Requires `firebase-admin` as a dev dependency of the admin app.
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";

async function main(): Promise<void> {
  const [email, flag] = process.argv.slice(2);
  const projectId = process.env.GOOGLE_CLOUD_PROJECT;
  if (!email || !projectId) {
    console.error("Usage: GOOGLE_CLOUD_PROJECT=<id> grant-admin-firebase.ts <email> [--revoke]");
    process.exit(2);
  }
  const revoke = flag === "--revoke";

  initializeApp({ credential: applicationDefault(), projectId });
  const auth = getAuth();
  const user = await auth.getUserByEmail(email);

  // setCustomUserClaims REPLACES all claims, so merge with what is already there.
  const claims = { ...(user.customClaims ?? {}) };
  if (revoke) delete claims.admin;
  else claims.admin = true;
  await auth.setCustomUserClaims(user.uid, claims);

  // Force existing sessions to re-authenticate so the change applies now.
  await auth.revokeRefreshTokens(user.uid);

  console.log(`${revoke ? "Revoked" : "Granted"} admin for ${email} (${user.uid}) in ${projectId}`);
}

main().catch((err: unknown) => {
  console.error("Failed:", err instanceof Error ? err.message : err);
  process.exit(1);
});
