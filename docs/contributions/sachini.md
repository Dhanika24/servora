
# Account and Portfolio Development Report

## Contributor Information

- Contributor: Sachini Hansani
- GitHub: Sachini-Hansani
- Project: Servora
- Group: 50
- Module: SE303.3 Mobile Application Development
- Feature branch: feature/account-portfolio
- Integration branch: development

## Contribution Overview

The Account and Portfolio module focuses on user
authentication, account security, personal profile
management, application preferences, provider
portfolio management and Help Centre functionality.

The development contributions focus on providing
a secure, accessible and user-friendly experience
for both customers and service providers.

## Contribution Summary

- Total contribution commits: 15
- Total pull requests: 11
- Assigned source files addressed: 8/8
- Development platform: Flutter and Dart
- Backend platform: Firebase
- Feature branch: feature/account-portfolio
- Integration branch: development

## Module Development

### 1. User Authentication

File: lib/features/authentication/accounts.dart

Module functionality:

- User registration and login.
- Email address validation.
- Registration password length validation.
- Registration password confirmation.
- Password visibility controls.
- Authentication mode switching.
- Password field lifecycle management.
- Customer and service provider account handling.
- Firebase Authentication integration.

### 2. Password Recovery

File: lib/features/authentication/recovery.dart

Module functionality:

- Password recovery interface.
- Email-based password reset handling.
- Email address validation.
- Option to use a different email address.
- Duplicate recovery submission prevention.
- Loading state management.
- User feedback and error handling.

### 3. Account Security

File: lib/features/authentication/security.dart

Module functionality:

- Account email update functionality.
- Email verification handling.
- Account password update functionality.
- Current password verification.
- New password confirmation.
- Password visibility management.
- Live password requirement indicators.
- Password reuse prevention.
- Accessible password validation feedback.
- Firebase reauthentication handling.

### 4. Account Settings

File: lib/features/settings/settings.dart

Module functionality:

- Account information management.
- Display name update handling.
- Member and provider profile consistency.
- Efficient profile database updates.
- Unsaved profile change detection.
- Discard confirmation dialogue.
- Navigation protection during profile updates.
- Profile update progress indicators.
- Account preference reset handling.
- Account sign-out functionality.

### 5. Application Preferences

File: lib/features/settings/preferences.dart

Module functionality:

- Application appearance settings.
- Light theme support.
- Dark theme support.
- System theme support.
- Theme preference persistence.
- Redundant preference update prevention.
- Saving state management.
- Notification preference management.

### 6. Profile Photograph Management

File: lib/features/settings/profile_photo.dart

Module functionality:

- Account profile photograph management.
- Profile image selection.
- Image readability validation.
- Image size validation.
- Profile photograph display.
- Loading and error state handling.
- Profile photograph privacy controls.

### 7. Provider Portfolio

File: lib/features/portfolio/portfolio.dart

Module functionality:

- Provider portfolio interface.
- Completed service record presentation.
- Service title and work summary search.
- Customer feedback search.
- Case-insensitive search functionality.
- Customer rating filters.
- Photograph reference filters.
- Combined search and filtering.
- Matching result counts.
- Search and filter reset controls.
- Loading and empty-result interfaces.
- Provider statistics and reward information.

### 8. Help Centre and Information

File: lib/features/settings/information.dart

Module functionality:

- Help Centre interface.
- Frequently asked questions.
- FAQ search functionality.
- Topic-based filtering.
- Matching question counts.
- Search and filter reset controls.
- Empty search result handling.
- Customer-specific guidance.
- Service provider-specific guidance.
- Accessible search feedback.
- Application privacy information.

## Technical Implementation

The Account and Portfolio module uses Flutter
and Dart for application interface development
and Firebase services for authentication and
data management.

Stateful widgets, text editing controllers,
asynchronous operations and input validation
are used to manage user interactions.

Firebase Authentication provides account
authentication, password recovery, email
verification and secure credential updates.

Cloud Firestore supports account information,
profile management and portfolio-related data.

Material Design components provide consistent
interfaces across the account and portfolio
features.

## Security and Privacy

The module incorporates security and privacy
considerations, including:

- Secure authentication through Firebase.
- Current password verification.
- Password confirmation and validation.
- Password visibility management.
- Email verification.
- Account reauthentication.
- Controlled access to profile information.
- Profile photograph validation.
- Contact information privacy.
- Protection against duplicate submissions.

## User Experience and Accessibility

The module incorporates usability and accessibility
features, including:

- Clear input validation messages.
- Accessible password visibility tooltips.
- Live password requirement feedback.
- Loading and progress indicators.
- Confirmation dialogues.
- Search and filtering controls.
- Clear empty-result messages.
- Consistent application appearance.
- Customer and provider-specific guidance.

## Pull Request Contributions

| Pull Request | Contribution |
| --- | --- |
| #6 | Password recovery and profile photo validation |
| #8 | Registration password validation |
| #9 | Account security and profile update handling |
| #10 | Appearance preference handling |
| #11 | Portfolio and Help Centre search and filtering |
| #13 | Account and portfolio contribution documentation |
| #14 | Authentication mode switching |
| #17 | Unsaved profile change protection |
| #20 | Registration password confirmation |
| #21 | Live password validation feedback |
| Final documentation PR | Account and portfolio development report |

## Development Technologies

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Shared Preferences
- Material Design
- Git
- GitHub
- GitHub Desktop
- GitHub Actions
- IntelliJ IDEA

## Development Workflow

The development work was organized through the
feature/account-portfolio branch.

Git and GitHub were used for version control,
contribution tracking and pull request management.

Pull requests were submitted for integration
into the development branch.

GitHub Actions supported automated verification
of application contributions.

AI-assisted development tools supported coding,
documentation and troubleshooting.

## Quality Assurance

The development process focused on:

- Input validation and error handling.
- Authentication security.
- Profile information consistency.
- Application state management.
- User interface consistency.
- Accessibility considerations.
- Code review and automated CI verification.

## Conclusion

The Account and Portfolio development contributions
cover authentication, account security, profile
management, application preferences, provider
portfolio functionality and Help Centre features.

The contributions improve application usability,
security, accessibility, input validation and
the overall user experience for both customers
and service providers.

The development work covers all eight assigned
source files, with a total of 15 contribution
commits and 11 pull requests.
