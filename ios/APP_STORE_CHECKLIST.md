# TaxRight App Store checklist (MacBook Pro, Xcode 27.2)

1. Open `ios/TaxRight/TaxRight.xcodeproj` in Xcode 27.2.
2. Select the TaxRight target → Signing & Capabilities.
   - Team should resolve to `M9N8RZNXP3`.
   - Bundle ID should be `com.shazmirshahi.taxright` (edit here if App Store Connect uses a different ID).
   - Confirm Automatically manage signing is on.
3. Choose **Any iOS Device (arm64)** as the run destination.
4. Product → Archive. Wait for the archive to finish.
5. In Organizer, select the archive → Distribute App → App Store Connect → Upload.
6. In App Store Connect, set:
   - Privacy Policy URL: `https://shaz010.github.io/taxright/privacy.html`
   - Support URL: `https://shaz010.github.io/taxright/support.html`
   - Category: Finance
   - Age rating questionnaire
   - Screenshots for iPhone and iPad
7. Confirm the uploaded build shows version 1.0 (1), then submit for review.

If signing fails, confirm the Apple Developer account that owns team `M9N8RZNXP3` is signed in under Xcode → Settings → Accounts.
