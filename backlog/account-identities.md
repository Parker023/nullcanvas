# Link multiple sign-in methods to one account

Separate user profiles from sign-in identities so one account can use Google,
GitHub, Apple, or a password without creating duplicate users.

- Identify OAuth accounts by provider plus stable subject ID, never email alone.
- Require an authenticated, explicit linking flow; support adding a password.
- Keep OAuth-only accounts passwordless and use generic unauthenticated errors.
