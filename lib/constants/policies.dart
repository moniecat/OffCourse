/// Shared legal text shown on the About screen and at Sign Up.
/// Bump [kPolicyVersion] whenever either text changes; the version a user
/// accepted is stored on their `users` document as `policyVersion`.
const String kPolicyVersion = '2026-12';

const String kPrivacyPolicy = '''Last updated: December 2026

OffCourse follows the Data Privacy Act of 2012 (Republic Act No. 10173).

1. Information We Collect
When you create an account we collect your name, email address and password. Your password is handled by Firebase Authentication and is never visible to the OffCourse team. You may also add a short bio, your Learner Reference Number (LRN) and a profile photo; these are optional. We store your quiz scores, number of attempts and time taken.

2. How We Use Your Information
Your information is used only to run OffCourse: to sign you in, save your progress and show the leaderboard. Other users see only your display name, profile photo and best scores. We do not sell, trade or share your personal data with third parties.

3. Data Storage and Security
Account and quiz data are stored in Google Firebase and encrypted in transit and at rest. Profile photos are stored with Cloudinary. Access to the data is restricted by role.

4. Retention
Your data is kept while your account is active. Accounts inactive for two years are notified by email and deleted after 30 days. When you delete your account, your profile and scores are removed immediately.

5. Your Rights
You may view and update your profile at any time, delete your account from Settings, and request a copy of your data by email. If you are under 18, please ask a parent or guardian to read this policy with you.

6. Contact
For privacy concerns, reach our Data Protection Officer at offcourse.support@gmail.com.''';

const String kTermsOfService = '''Last updated: December 2026

1. Acceptance of Terms
By using OffCourse, you agree to these Terms of Service. If you do not agree, please do not use the app.

2. Use of the App
OffCourse is provided for educational purposes. You agree to use the app only for lawful, personal, and non-commercial purposes.

3. Intellectual Property
All content within OffCourse is the property of the OffCourse team and may not be reproduced without permission.

4. Limitation of Liability
OffCourse is provided "as is." We are not liable for any loss of data, academic results, or damages arising from use of the app.

5. Changes to Terms
We may revise these terms at any time. Continued use of the app implies acceptance of any updated terms.''';
