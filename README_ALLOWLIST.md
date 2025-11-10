# Email Allowlist System Implementation

This document explains the email allowlist system implemented in the Bluetooth Attendance App.

## Overview

The app now enforces strict email allowlists for registration and login. Only emails present in the respective Firestore collections can register/login for their roles.

## Firestore Collections

### allowedTeachers
- Contains documents with `email` field
- Example: `{ email: 'teacher1@tce.edu' }`

### allowedStudents
- Contains documents with `email` field
- Example: `{ email: 'student1@student.tce.edu' }`

## Implementation Details

### AllowlistService
- Located at `lib/services/allowlist_service.dart`
- Provides methods to check if an email is allowed for teacher or student roles
- Uses Firestore queries to check exact email matches

### Updated Pages

#### Login Page (`lib/pages/login_page.dart`)
- Added role selection (Student/Teacher)
- Checks allowlist before attempting login
- Shows error: "Email not pre-approved for registration. Contact admin." if not allowed

#### Register Page (`lib/pages/register_page.dart`)
- Checks allowlist before creating account
- Shows error: "Email not pre-approved for registration. Contact admin." if not allowed

## Security Rules

### firestore.rules
- Only authenticated users can read allowlist collections (for checking)
- Only admin user (admin@tce.edu) can write/modify allowlist collections
- Update the admin email in rules as needed

## Sample Data Setup

### Using Firebase Console
1. Go to Firebase Console > Firestore Database
2. Create collection `allowedTeachers`
3. Add documents with field `email` and values like:
   - teacher1@tce.edu
   - teacher2@tce.edu
4. Create collection `allowedStudents`
5. Add documents with field `email` and values like:
   - student1@student.tce.edu
   - student2@student.tce.edu

### Using Admin SDK
- See `sample_data_setup.js` for Node.js script example
- Requires Firebase Admin SDK setup

## Adding More Emails

### Via Firebase Console
- Navigate to the collection
- Click "Add document"
- Add field `email` with the new email address

### Via Admin Panel (Future Enhancement)
- Create an admin interface in the app
- Authenticate admin users
- Allow adding/removing emails from collections

## Best Practices

1. **Security**: Keep admin credentials secure
2. **Backup**: Regularly backup Firestore data
3. **Monitoring**: Monitor authentication attempts
4. **Updates**: Update allowlists as needed through admin channels
5. **Testing**: Test with sample emails before production

## Error Handling

- Network errors are handled gracefully
- Clear error messages guide users to contact admin
- No sensitive information exposed in errors

## Future Enhancements

- Admin dashboard for managing allowlists
- Bulk email import functionality
- Email verification workflows
- Audit logs for allowlist changes
