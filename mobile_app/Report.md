# Mobile App Project Review

## Executive Summary

The mobile application has a strong draft-survey workflow, local Drift storage, live camera capture, OCR evidence, offline queue support, profile management, and PDF sharing. However, several issues can produce fabricated survey readings or calculations, hide synchronization failures, expose protected routes, or ship an unacceptable Android/iOS release build.

## Critical and High Priority

### 1. Missing readings are silently replaced with fallback values

**Finding**

`ActiveSurveyState.getReadingValue()` supplies hard-coded or derived readings when a station is missing. Port-side capture only requires FP, MP, AP, and MS, but all six readings are submitted:

- Missing FP can be copied from FS.
- Missing FS can be copied from FP.
- Missing AP can be copied from AS.
- Missing AS can be copied from AP.
- Missing MP can be calculated from FP and AP.
- Missing MS can be calculated from FS and AS.

The summary is labeled `OCR`, `Verified`, or `Auto/Default`, but a fallback reading may appear to be a real measurement.

**Solution**

- Never calculate a survey result until every reading required by the selected alongside side is real and verified.
- Remove hard-coded fallback readings from submission and calculation.
- Store missing readings explicitly as `null`.
- Show `Missing` and block `Calculate`, `Submit`, and PDF generation until all required stations are captured.
- Clearly distinguish derived display values from captured readings and do not submit derived values as field measurements.

Relevant files: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`, `lib/features/draft_survey/presentation/pages/draft_readings_summary_page.dart`

### 2. Default hydrostatic data can create fictitious displacement results

**Finding**

When a vessel has fewer than two hydrostatic points or no server/cached table, the calculator substitutes a generated default 29-point table and uses default vessel dimensions/lightship values.

**Solution**

- Refuse to calculate when no valid vessel hydrostatic table is available.
- Validate at least two unique, increasing draft points and required table fields.
- Enforce server/cached data provenance and vessel identity.
- Block survey submission and PDF generation until a valid table has been loaded.
- Remove or clearly isolate demo-only profiles; never use them in production.

Relevant files: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`, `lib/features/ships/presentation/pages/ship_particulars_page.dart`

### 3. Offline synchronization failures are silently swallowed

**Finding**

Local database writes are wrapped in empty `catch` blocks, and the sync loop removes queue entries but does not update retry counts or persist the last error. Several sync paths catch and discard errors.

**Solution**

- Never silently swallow survey or evidence persistence failures.
- On database/API failure, set and show a persistent sync status.
- Increment `attemptCount`, set `availableAt` with backoff, and store `lastError`.
- Keep queue entries until server acknowledgment succeeds.
- Retry media and JSON evidence independently and do not remove a queue item until both required operations succeed.
- Expose failed queue items in UI for retry and support diagnostics.

Relevant files: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`, `lib/features/draft_survey/data/repositories/draft_reading_evidence_repository.dart`, `lib/features/synchronization/data/repositories/local_sync_repository.dart`

### 4. Survey submission can succeed locally even when the local save fails

**Finding**

The survey database write is caught and discarded. The app then tries server sync and proceeds to the success screen even if local persistence failed.

**Solution**

- Make database persistence a required transaction before navigation to success.
- If server sync fails, save the complete survey first and show a confirmed offline state.
- If local persistence fails, block submission and display a retryable error.
- Do not claim “Successfully Submitted” until local save and server state are both known.

Relevant file: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`

### 5. Protected routes are not guarded

**Finding**

GoRouter routes, including dashboard and admin screens, do not have authentication or role redirect guards. Protected pages can be reached directly after app launch or through deep links.

**Solution**

- Add route refresh and redirect logic based on session validation and cached role.
- Guard dashboard/profile/survey/admin routes.
- Return unauthenticated users to the login page.
- Restrict admin routes to authenticated admin role on both UI and API.
- Ensure deep links cannot bypass logout or role boundaries.

Relevant files: `lib/app/router/app_router.dart`, `lib/features/dashboard/presentation/pages/home_page.dart`

### 6. Android release signing uses the debug key

**Finding**

The release build explicitly uses `signingConfigs.getByName("debug")`.

**Solution**

- Create and secure a production keystore.
- Store signing secrets outside source control.
- Configure release-only signing in Gradle.
- Add CI checks to reject debug-signed release artifacts.

Relevant file: `android/app/build.gradle.kts`

### 7. Android package and app identifiers are placeholders

**Finding**

The namespace and application ID remain `com.example.surviwer`, and the Android label is lowercase `surviwer`.

**Solution**

- Define the final reverse-domain application ID and namespace.
- Update Android package declarations and migration metadata if an existing Play package already exists.
- Set a user-facing app name and consistent launcher label.
- Verify Firebase and Google configuration match the final package ID.

Relevant files: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`

### 8. Offline mode trusts a cached user without server role/status verification

**Finding**

The login restore flow allows dashboard access with a cached user while offline. It does not validate that the account is still active or verify the current role.

**Solution**

- Define an explicit offline-session validity period.
- Cache role, active status, default vessel, and expiration metadata.
- Revalidate on every server reconnect.
- Disable admin actions offline or require server reauthorization.
- Lock out accounts immediately if a server status check reports inactive/deleted/role-changed.

Relevant files: `lib/features/dashboard/presentation/pages/home_page.dart`, `lib/features/dashboard/presentation/pages/dashboard_page.dart`

## Data and Calculation Bugs

### 9. Hydrostatic calculations are not blocked for invalid ship particulars

**Finding**

Missing or invalid API values can fall back to profile defaults such as LBP 222 m, LBM 222 m, and lightship 7100 MT.

**Solution**

- Require LBP, LBM, lightship, forward/mid/aft mark distances, and table coverage.
- Reject zero, negative, or non-finite values.
- Show vessel-specific validation errors.
- Record the exact ship particulars and table version used for each calculation.

Relevant file: `lib/features/ships/domain/entities/ship.dart`

### 10. Hydrostatic table parsing silently converts invalid values to zero

**Finding**

The `_parsePoints()` function converts missing/non-numeric values to `0.0`. This can create a zero draft or invalid displacement point instead of rejecting bad data.

**Solution**

- Validate every required point field.
- Reject duplicate drafts and descending/non-monotonic tables.
- Reject negative/zero draft, negative displacement, or missing TPC/LCF/MCTC fields.
- Never cache or use a partially parsed table.

Relevant file: `lib/features/ships/presentation/pages/ship_particulars_page.dart`

### 11. Survey discrepancy logic does not consistently match shore-scale reconciliation

**Finding**

The active survey implementation calculates discrepancy as draft-survey cargo minus B/L cargo, while the UI also presents a separate shore-scale figure. The dashboard/admin data model may compare shore scale against draft-survey cargo.

**Solution**

- Define one approved reconciliation model.
- Separate B/L short/excess and shore-scale discrepancy.
- Use same sign conventions in mobile, API, web admin, PDF, and CSV.
- Add tests for positive, negative, zero, and missing figures.

Relevant files: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`, `lib/features/draft_survey/presentation/pages/survey_summary_page.dart`

### 12. Submitted readings may be partial-derived and not the original observations

**Finding**

The payload submits all six getters, including fallback/derived readings, rather than only captured station readings.

**Solution**

- Submit a station map containing only actual captured or user-confirmed values.
- Include individual observation IDs and source/model metadata.
- Store derived MP/MS values separately as calculation outputs.
- Recalculate on the server and return accepted calculation values.

Relevant file: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`

### 13. Server-side vessel matching fallback is fragile

**Finding**

When `vessel_id` is empty, survey submission searches vessels by name/IMO and silently uses a name match. This can associate a survey with the wrong vessel.

**Solution**

- Always require a stable server vessel ID.
- Remove name-only fallback matching.
- If an IMO/name mismatch occurs, block submission and ask the user to reselect.
- Cache IMO and vessel ID together and validate them on sync.

Relevant file: `lib/features/draft_survey/presentation/providers/active_survey_provider.dart`

## OCR and Camera Bugs

### 14. Stability is based on a fixed 0.03 m threshold

**Finding**

Live capture and gallery capture require recent readings within 0.03 m, but this threshold is not device/configuration-calibrated and is applied to unfiltered OCR samples.

**Solution**

- Use confidence-weighted and outlier-filtered samples.
- Make the stability threshold configurable by vessel/environment.
- Require a minimum number of successful, high-confidence reads.
- Show sample timestamps and rejected outliers.

Relevant files: `lib/features/draft_survey/presentation/pages/live_draft_camera_page.dart`, `lib/features/draft_survey/presentation/pages/capture_drafts_page.dart`

### 15. OCR confidence is not calibrated

**Finding**

Decimal matches always receive 94%, meter notation 86%, and compact values 78%, regardless of image quality or recognition geometry.

**Solution**

- Replace parser-fixed confidence with a measured OCR confidence model.
- Combine text confidence, box geometry, parsing consistency, brightness, and stability.
- Surface low-confidence readings prominently.
- Track corrected readings for model retraining.

Relevant file: `lib/features/draft_survey/domain/services/draft_ocr_service.dart`

### 16. OCR parser may misread unrelated numbers

**Finding**

The parser returns the first plausible decimal or compact number, even if it comes from a hull ID, reference text, or another mark.

**Solution**

- Add station-specific and image-region-aware extraction.
- Reject implausible numbers and multiple conflicting candidates.
- Preserve raw OCR and selected candidate provenance.
- Require explicit surveyor verification for low-confidence or ambiguous results.

Relevant file: `lib/features/draft_survey/domain/services/draft_ocr_service.dart`

### 17. Live camera lifecycle is not fully robust

**Finding**

Camera disposal and reinitialization can leave old lifecycle state, and camera exceptions are displayed directly to users.

**Solution**

- Set `_controller = null` when disposing/inactive.
- Cancel timers and in-flight capture work before lifecycle transitions.
- Reinitialize after resume safely.
- Show a user-friendly permission/error state and retry action.
- Disable capture if OS camera permission is denied.

Relevant file: `lib/features/draft_survey/presentation/pages/live_draft_camera_page.dart`

### 18. Evidence media may not remain available for sync

**Finding**

Media paths are stored in Drift, but evidence files can be removed by the OS or app cleanup. The sync queue stores local paths instead of durable content IDs.

**Solution**

- Copy evidence into app-managed, backed-up or retained storage.
- Use unique evidence IDs and durable relative paths.
- Encrypt sensitive media or document retention requirements.
- Verify file existence before queueing.
- Retry/recover missing media explicitly without losing JSON evidence.

Relevant file: `lib/features/draft_survey/data/repositories/draft_reading_evidence_repository.dart`

## Authentication and Account Bugs

### 19. Firebase auth provider and API auth repository serve separate concepts

**Finding**

The app defines a Firebase auth repository and provider, but login/register/OTP/password flows use the API repository. This split can produce inconsistent session state.

**Solution**

- Choose API bearer auth or Firebase auth as the system of record.
- Implement one session repository and one auth provider.
- Remove unused Firebase login code or integrate it correctly.
- Return consistent role, account status, and default-vessel data after every auth flow.

Relevant files: `lib/features/authentication/presentation/providers/auth_providers.dart`, `lib/features/authentication/data/repositories/firebase_auth_repository.dart`, `lib/features/authentication/data/repositories/api_auth_repository.dart`

### 20. Password/OTP validation is not consistently enforced

**Finding**

Login, registration, reset, and OTP dialogs perform only partial client validation. Reset password allows weak or invalid values to reach the API, and no code expiry/resend policy is visible.

**Solution**

- Add reusable identifier, OTP, and password validators.
- Enforce 8-character minimum and clear complexity policy.
- Enforce OTP code format and resend cooldown.
- Show field-level errors rather than generic snack bars.
- Prevent repeated submissions while OTP/reset requests are in progress.

Relevant file: `lib/features/dashboard/presentation/pages/home_page.dart`

### 21. Account deletion and logout are not consistent

**Finding**

Account deletion clears only token/cached user locally. Server logout is not awaited by account deletion or called consistently after profile actions.

**Solution**

- Call server logout/revoke after account deletion.
- Clear Drift-sensitive local data according to data-retention policy.
- Confirm deletion and wait for server acknowledgement.
- Disable concurrent operations during logout/deletion.

Relevant file: `lib/features/dashboard/presentation/pages/profile_page.dart`

## UX and Product Findings

### 22. Login branding and sizing need product cleanup

**Finding**

The login screen uses a generic boat icon as a brand mark, while ship imagery and app styling do not consistently present a production vessel-survey identity.

**Solution**

- Use the approved Vessel Draft Survey logo.
- Increase readable text and reduce oversized login fields if needed.
- Lower visual background weight.
- Add support contact details and clear password reset/create account actions.

Relevant file: `lib/features/dashboard/presentation/pages/home_page.dart`

### 23. Survey history search triggers a network request on every keystroke

**Finding**

The history and dashboard search handlers reload immediately as text changes, creating excessive API traffic and race conditions.

**Solution**

- Debounce search input.
- Cancel stale requests.
- Use server pagination and stable sorting.
- Add loading/empty/error states.
- Preserve scroll position and avoid repeated full reloads.

Relevant files: `lib/features/dashboard/presentation/pages/dashboard_page.dart`, `lib/features/dashboard/presentation/pages/survey_history_page.dart`

### 24. Survey details do not show enough audit evidence

**Finding**

Past survey details show limited figures and do not expose readings, OCR observations, manual corrections, evidence media, or calculation provenance.

**Solution**

- Add all six readings and source status.
- Show OCR raw text, confidence, model version, image/video, correction reason, reviewer, and timestamps.
- Add approved report and share controls.
- Display server and local sync state.

Relevant files: `lib/features/dashboard/presentation/pages/survey_details_page.dart`, `lib/features/dashboard/presentation/pages/survey_history_page.dart`

### 25. PDF/report template may differ from the approved survey format

**Finding**

The app generates a PDF independently and does not share a confirmed template or calculation payload with the web admin.

**Solution**

- Obtain and implement the final approved PDF template.
- Share calculation/report schemas and labels with web admin.
- Include vessel particulars, readings, observation evidence, hydrostatic version, reconciliation, signatures, and timestamps.
- Generate PDFs from immutable server records where possible.

Relevant file: `lib/features/draft_survey/presentation/pages/survey_report_page.dart`

### 26. Normal users have limited server-backed data workflows

**Finding**

The dashboard supports default vessel selection and survey history, but offline local cache and server APIs do not clearly establish sharing by vessel or role.

**Solution**

- Define normal-user, surveyor, and admin permissions.
- Share vessel survey history according to vessel assignment and approved role.
- Add sorting/filtering by vessel, IMO, date, port, type, and status.
- Prevent normal users from modifying surveyor/admin records.

Relevant file: `lib/features/dashboard/presentation/pages/dashboard_page.dart`

## Platform and Release Findings

### 27. iOS build bundle and display identity require verification

**Finding**

The iOS display name is `Surviwer`, but bundle ID and production signing metadata must be checked against App Store configuration.

**Solution**

- Confirm or change the bundle identifier to the final production identifier.
- Configure release signing and provisioning in Xcode/CI.
- Add required Google Sign-In URL schemes and Firebase configuration if Google auth is enabled.
- Verify camera/photo privacy strings and supported orientation behavior.

Relevant files: `ios/Runner/Info.plist`, `ios/Runner.xcodeproj/project.pbxproj`

### 28. Android and iOS privacy permissions need store-review review

**Finding**

The app requests camera and photo-library access for survey evidence, but account, media retention, and sharing behavior are not documented.

**Solution**

- Document why camera/photos are collected.
- Request permissions at point of use.
- Add Android 13 photo/media permissions and iOS usage strings where required.
- Add deletion/retention controls and privacy policy links.

Relevant files: `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist`

### 29. Firebase configuration is optional but related providers are not isolated

**Finding**

Firebase initialization is disabled by default and Google/Firebase auth code may remain inactive, while API login is the actual login path.

**Solution**

- Remove unused Firebase dependencies/provider code if Firebase is not used.
- Or fully configure Firebase for the chosen auth strategy and disable API bearer login if duplicate systems are not required.
- Prevent two user identity systems from assigning different IDs.

Relevant files: `lib/bootstrap.dart`, `lib/app/config/app_config.dart`, `lib/features/authentication/presentation/providers/auth_providers.dart`

## Testing Gaps

### 30. Critical mobile paths have too little behavior coverage

**Finding**

Existing tests cover calculator examples, basic OCR parsing, app config, and foundation widget rendering. Missing coverage includes:

- Authentication session restoration and logout
- Route guards and admin-role access
- Missing/derived readings
- Invalid hydrostatic tables
- Offline queue retry, retry count, and media sync
- Evidence provenance and manual corrections
- Camera lifecycle and permission denial
- Profile save/delete
- Survey history pagination/search
- PDF generation and sharing
- Android/iOS release configuration

**Solution**

- Add unit tests for calculator boundaries and invalid tables.
- Add OCR ambiguity and no-result tests.
- Add provider/notifier tests for missing readings and submission.
- Add Drift integration tests for queue and evidence records.
- Add widget tests for login, role guards, offline banner, summary, and submission.
- Add integration tests for API sync and media upload.
- Add release configuration checks in CI.

Relevant files: `test/draft_survey_calculator_test.dart`, `test/draft_ocr_service_test.dart`, `test/widget_test.dart`

## Recommended Delivery Sequence

1. Remove fallback readings and default hydrostatic calculations from production survey flow.
2. Add authentication/role route guards and server role/status validation.
3. Make local persistence and offline queue failures visible and retryable.
4. Fix Android release signing and package identifiers.
5. Validate vessel particulars and hydrostatic table data before calculation.
6. Add two reconciliation rules: B/L short/excess and shore-scale discrepancy.
7. Calibrate OCR and add ambiguity/low-confidence handling.
8. Complete evidence retention, secure sync, and audit metadata.
9. Standardize mobile and web PDF/report templates.
10. Add the missing provider, Drift, widget, and integration test coverage.
