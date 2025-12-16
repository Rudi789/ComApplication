/*
Node script to create or promote an admin user using Firebase Admin SDK.

Usage:
  1) Place your Firebase service account JSON at the project root or set
     the environment variable SERVICE_ACCOUNT_PATH to point to it.
     (Downloaded from Firebase Console -> Project Settings -> Service Accounts)

  2) Install dependencies in the repo (one-time):
     npm init -y
     npm install firebase-admin dotenv

  3) Run:
     node scripts/create_admin.js admin@example.com MyP@ssw0rd "Full Name"

  The script will:
   - create a Firebase Auth user (if not exists)
   - set a custom claim { admin: true }
   - create/update a Firestore document at `users/{uid}` with role: 'admin'

Security: Keep the service account file private. Use this script only in a
trusted environment (local dev or CI with restricted keys).
*/

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function main() {
  const args = process.argv.slice(2);
  if (args.length < 2) {
    console.error('Usage: node scripts/create_admin.js <email> <password> [fullName]');
    process.exit(2);
  }

  const email = args[0];
  const password = args[1];
  const fullName = args[2] || email.split('@')[0];

  // Service account path: prefer SERVICE_ACCOUNT_PATH env var, fallback to ./serviceAccountKey.json
  const serviceAccountPath = process.env.SERVICE_ACCOUNT_PATH || path.join(__dirname, '..', 'serviceAccountKey.json');

  if (!fs.existsSync(serviceAccountPath)) {
    console.error('Service account JSON not found at', serviceAccountPath);
    console.error('Set SERVICE_ACCOUNT_PATH to point to your service account JSON or place it at project root as serviceAccountKey.json');
    process.exit(1);
  }

  const serviceAccount = require(serviceAccountPath);

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });

  const auth = admin.auth();
  const db = admin.firestore();

  try {
    // Try to find an existing user by email
    let userRecord;
    try {
      userRecord = await auth.getUserByEmail(email);
      console.log('User already exists:', userRecord.uid);
    } catch (err) {
      // If not found, create
      if (err.code === 'auth/user-not-found' || err.code === 'auth/user-not-found') {
        console.log('Creating user...');
        userRecord = await auth.createUser({
          email: email,
          password: password,
          displayName: fullName,
          emailVerified: true,
        });
        console.log('Created user:', userRecord.uid);
      } else {
        throw err;
      }
    }

    // Set custom claim admin = true
    await auth.setCustomUserClaims(userRecord.uid, { admin: true });
    console.log('Set custom claim: admin=true');

    // Ensure Firestore user doc exists and has role: 'admin'
    const userDocRef = db.collection('users').doc(userRecord.uid);
    await userDocRef.set(
      {
        uid: userRecord.uid,
        email: email,
        fullName: fullName,
        role: 'admin',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        isEmailVerified: true,
      },
      { merge: true }
    );

    console.log('Wrote users/{uid} document with role=admin');
    console.log('Done. You can now log in with:', email);
    process.exit(0);
  } catch (e) {
    console.error('Error:', e);
    process.exit(1);
  }
}

main();
