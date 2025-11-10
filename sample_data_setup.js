// Sample data setup for Firestore allowlist collections
// Run this in Firebase Console > Firestore > Add data or use Firebase Admin SDK

// Sample allowedTeachers collection
const allowedTeachers = [
  { email: 'teacher1@tce.edu' },
  { email: 'teacher2@tce.edu' },
  { email: 'hod@tce.edu' }
];

// Sample allowedStudents collection
const allowedStudents = [
  { email: 'student1@student.tce.edu' },
  { email: 'student2@student.tce.edu' },
  { email: 'student3@student.tce.edu' }
];

// To add via Firebase Admin SDK (Node.js):
const admin = require('firebase-admin');
const serviceAccount = require('./path/to/serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

// Add teachers
allowedTeachers.forEach(async (teacher) => {
  await db.collection('allowedTeachers').add(teacher);
  console.log(`Added teacher: ${teacher.email}`);
});

// Add students
allowedStudents.forEach(async (student) => {
  await db.collection('allowedStudents').add(student);
  console.log(`Added student: ${student.email}`);
});

// Manual setup in Firebase Console:
// 1. Go to Firebase Console > Firestore Database
// 2. Create collection "allowedTeachers"
// 3. Add documents with field "email" and values from allowedTeachers array
// 4. Create collection "allowedStudents"
// 5. Add documents with field "email" and values from allowedStudents array

// For adding more emails later:
// - Use Firebase Console to manually add documents
// - Or create an admin panel in your app with proper authentication
// - Or use Firebase Admin SDK in a server-side script
