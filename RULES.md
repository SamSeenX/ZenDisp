# RULES.md - Project Guidelines

## Code Style and Constraints

* Every Swift source file must stay under 200 lines of code.
* Single responsibility principle per module.
* Zero third-party dependencies. Use standard macOS system SDKs only.
* Never use semicolons or em dashes in documentation and comments.
* Always build and verify binaries using the terminal build script.
* Maintain clean teardown hooks so virtual displays and event taps release reliably on quit or reset.
* Version releases must update the Homebrew tap at `/Users/samseen/DEV/samseen/homebrew-apps/Casks/zendisp.rb` with the new version and DMG SHA-256 checksum so `brew install SamSeenX/apps/zendisp` stays current.
