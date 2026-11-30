/**
 * Direct Firebase Firestore Upload Script
 * 
 * Usage:
 * 1. Download your service account key from:
 *    Firebase Console -> Project Settings -> Service Accounts -> "Generate new private key"
 * 2. Save it as "serviceAccountKey.json" in this directory.
 * 3. Run:
 *    npm install firebase-admin
 *    node scripts/import_to_firestore.js
 */

const fs = require('fs');
const path = require('path');

const keyPath = path.join(__dirname, '..', 'serviceAccountKey.json');
const dataFile = path.join(__dirname, '..', 'textiles_database_export.json');

if (!fs.existsSync(keyPath)) {
  console.error('\n❌ serviceAccountKey.json not found in project root!');
  console.log('To import data directly to Firebase Firestore:');
  console.log('1. Go to https://console.firebase.google.com/');
  console.log('2. Project Settings -> Service Accounts -> Generate new private key');
  console.log('3. Save file as "serviceAccountKey.json" at d:\\TEXTILES\\serviceAccountKey.json');
  console.log('4. Run: npm install firebase-admin && node scripts/import_to_firestore.js\n');
  process.exit(1);
}

const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const serviceAccount = require(keyPath);

initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();

async function importData() {
  const rawData = fs.readFileSync(dataFile, 'utf-8');
  const data = JSON.parse(rawData);

  console.log('🚀 Starting import to Cloud Firestore...');

  for (const collectionName of Object.keys(data)) {
    const docs = data[collectionName];
    console.log(`\n📂 Importing collection: ${collectionName} (${Object.keys(docs).length} records)`);

    const batch = db.batch();
    for (const [docId, docData] of Object.entries(docs)) {
      const docRef = db.collection(collectionName).doc(docId);
      batch.set(docRef, docData, { merge: true });
      console.log(`  ✓ Added document: ${docId}`);
    }
    await batch.commit();
  }

  console.log('\n🎉 Successfully uploaded all records to Firebase Cloud Firestore!');
  process.exit(0);
}

importData().catch((err) => {
  console.error('❌ Error uploading data:', err);
  process.exit(1);
});
