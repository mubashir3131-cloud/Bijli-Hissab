# Firestore Setup — Bijli Hisab

## 1. Confirm Firebase project

```bash
firebase login
firebase projects:list
firebase use <your-firebase-project-id>
```

## 2. Deploy Firestore security rules

The project includes `firestore.rules` in the root.

```bash
firebase deploy --only firestore:rules
```

## 3. Access model implemented

- `users/{uid}/**`: only the signed-in user with the same UID can read/write their own data.
- `tariff_config/{discoId}`: any authenticated user, including anonymous users, can read. Only users with custom claim `admin: true` can write.
- `appliances_catalog/{applianceId}`: any authenticated user, including anonymous users, can read. Only users with custom claim `admin: true` can write.
- Everything else is denied by default.

## 4. Create an admin user claim

Use Firebase Admin SDK from a trusted backend or one-off script only. Do not do this from the Flutter app.

```js
await admin.auth().setCustomUserClaims('<UID>', { admin: true });
```

After setting the claim, the admin user must sign out and sign in again so the new token contains the claim.
