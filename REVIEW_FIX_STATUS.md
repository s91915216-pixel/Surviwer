# Review implementation status

Scope: the supplied web-admin and mobile-app reviews, including the backend endpoints they depend on. This is an implementation record, not production sign-off.

## Verified results

- Browser smoke tests with mocked API responses passed at 1440, 768 and 390 px. Covered persisted API settings, composed fleet filters, member role filters, confirmation dialogs/Escape, hydrostatic sorting/interpolation, zero readings, financial validation, seven-column dashboard rows, and absence of page-wide horizontal overflow.
- `node --test tools/test_admin_review.cjs`: five tests passed (CSV injection/quoting, reconciliation signs/missing values, API-origin validation, media allowlisting, JavaScript syntax in all operational pages).
- `dart tools/test_mobile_core.dart`: passed calculation fixtures, invalid/missing/duplicate hydrostatic tables, OCR ambiguity/unrelated numbers, reconciliation boundaries, and capture-stability checks.
- `php tools/test_backend_calculator.php`: passed the matching backend calculation fixture and invalid-table checks. Mobile/API fixture results match.
- PHP syntax checks passed for the edited controllers, calculator, CORS configuration, audit service and migrations.
- The 12 maintained admin HTML/JavaScript/CSS files were synchronized into `backend/public/admin` and checked byte-for-byte with `tools/sync_admin_copy.py`.
- Full Flutter suite: **32 tests passed**, including API cancellation/session expiry, route guards, missing observations, transactional queue rollback, media retry checkpoints, OCR quality, and v1/v3 database upgrades. Dependencies and generated Drift/plugin outputs were regenerated with isolated Flutter 3.50.3 / Dart 3.14.3.
- Full Laravel suite: **32 tests / 137 assertions passed** using isolated PHP 8.4.29. Coverage includes access control, dependencies, actual evidence-photo embedding in immutable approved PDFs, review retry idempotency, invalidation of calculations after reading changes, and explicit/idempotent CLI provisioning of a review-only administrator without overwriting or promoting existing accounts.
- Composer dependencies were updated to resolve audit findings; the completed Composer audit reported zero advisories. Isolated runtime/tool directories do not replace the machine's global SDK/PHP/JDK configuration.
- Final Dart analyzer completed with zero errors and warnings; informational style/deprecation notices remain. Android/iOS release-configuration checks passed. UTF-8 validation passed for 197 maintained source files.
- Android debug APK built successfully (291 Gradle tasks): `mobile_app/build/app/outputs/flutter-apk/app-debug.apk`, 223,573,003 bytes. APK manifest verifies development ID `app.vesseldraftsurvey.mobile.dev`, version 1.0.0, min SDK 24 / target 36, correct launch activity and ARM32/ARM64/x86_64 libraries. No physical/emulator device was connected; successful compilation is not a device acceptance result.
- Railway connection and the explicitly approved CORS-only production deployment completed: deployment `6a5d6f45-a4ee-4652-aee8-c9a7404a475b`. Both Firebase origins passed live POST/PUT/DELETE preflights with matching origin and Authorization/Content-Type/Accept headers; an unapproved origin received no CORS permission. Full local backend/admin changes have not been published by this deployment.

## Web-admin points

| Review point | Implementation / remaining work |
|---|---|
| 1 CORS | Exact Firebase/admin/API origins configured. Approved Railway CORS-only deployment completed; both Firebase admin origins pass live POST/PUT/DELETE preflight checks and an unapproved origin is denied CORS permission. Authenticated production login/mutations still require a real administrator session for acceptance. |
| 2 API setting | Login restores the saved API origin; login/reset validate HTTP(S), credentials, path/query/fragment. |
| 3–4 Media/PDF URLs | Shared API-host resolver, explicit media-origin allowlist, escaped report attributes/text. |
| 5 Delete safeguards | Accessible confirmation, self-deletion checks, server dependency checks including retained surveys, deletion audit table/service, success notification. Run migrations before using these endpoints. |
| 6 Financial edits | Dedicated form, required nonnegative finite MT values, missing versus zero handling, inline field/server errors. |
| 7 Dashboard | Loading/empty colspans are seven. |
| 8–9 Hydrostatics | Sort loaded data, reject duplicate drafts, validate upload values, render all rows in a horizontally scrollable table with total row count. |
| 10 Fleet filters | Search/status compose; matching count and no-match message. |
| 11 Zero readings | Null/empty handling preserves zero in inspector/export/report paths. |
| 12 Logout | Local credentials clear immediately; bounded background revocation and redirect. |
| 13–14 Roles/session | Roles and approval status displayed, admin-only API routes retained, pending surveyors blocked, configurable inactivity warning/expiry and consistent 401/403 handling. |
| 15 CSV | Every cell goes through formula protection and CSV quoting; regression tests added. |
| 16–17 Members | Users & Surveyors naming; search, role, base port, assigned vessel, approval, active/recent filters. Surveyor approval is separate from normal registration. |
| 18 Dialogs | Native alert/confirm/prompt flows replaced with shared notifications and form/confirmation dialogs. Existing shell focus handling retained. |
| 19 Responsive tables | Browser tests at desktop/tablet/mobile; dashboard/member overflow found and corrected. |
| 20 Evidence | Validated photo/video previews and original links; station/final reading/time/reviewer/low-confidence or missing states, and explicit media-load errors. Physical device testing remains. |
| 21 Reconciliation | Existing draft-survey minus B/L rule retained and labeled explicitly; shore discrepancy is shore minus draft survey. Sign/zero/missing tests added. Stakeholder approval of labels/thresholds remains. |
| 22 PDF | Web and synced mobile reports use the same server-generated PDF/schema. Approval stores an immutable report snapshot; controlled Blade markup escapes content, restricts media paths and disables remote/PHP/JavaScript execution. Missing calculations block approval; modified observations invalidate stale calculations. PDF response/download regression tests pass. Template v1 still requires client acceptance; no legal signature is claimed. |
| 23 Offline terminology | Admin connection UI now describes server connection/refresh. No offline admin data store was introduced. |
| Accessibility | Keyboard-operable survey cards, visible focus, decorative SVG semantics, live notices, native accessible dialogs and scrollable table regions. |

## Mobile-app points

| Review point | Implementation / remaining work |
|---|---|
| 1 Missing readings | Removed substituted/derived station readings. Missing values remain null in the observation map; six observed/verified stations are required because both production calculator and API require six. Capture UI includes all six. |
| 2 Default hydrostatics | Generated production fallback table/profile removed; invalid/missing vessel table blocks calculation/submission/report routes. |
| 3–4 Persistence/sync | Required survey+queue transaction, visible errors, persistent retry count/error/backoff, JSON/photo/video acknowledgment checkpoints, queue retained until all required operations acknowledge. Pending-sync diagnostics/retry screen added. |
| 5 Route guards | Server-validated authentication/role redirects; calculation/report deep links require valid survey state. |
| 6 Android signing | Debug release signing removed. Release requires external signing properties and a production application ID. Artifact certificate/ID/debuggable verifier added. Actual production key/signing verification remains external. |
| 7 Android identity | Display name and internal namespace updated. Final registered store application ID was not found; release is blocked until explicitly supplied as a Gradle property. |
| 8 Offline session | Eight-hour validated cache lifetime, active/role/approval checks, offline admin blocked, resume/reconnect validation and role-change reauthentication. Account switches cannot consume another account's pending queue. |
| 9–10 Vessel data | No fabricated dimensions/lightship; required finite particulars, strict full-table parsing/coverage, duplicate/non-monotonic/invalid fields rejected. Complete vessel particulars cached by stable ID. |
| 11 Reconciliation | Separate B/L short/excess and shore discrepancy, consistent signs/units, core regression tests. Business approval remains. |
| 12 Observations | Payload contains observed values plus observation IDs/source/model/timestamp metadata; no fallback readings submitted. Server still recalculates. |
| 13 Vessel matching | Name-only search fallback removed; stable server ID and IMO are checked before sync. |
| 14 Stability | Configurable tolerance, timestamped samples, low-confidence rejection when confidence exists, consistent recent-window/weighted-mean behavior. Real device/vessel/environment calibration remains required. |
| 15 Confidence | Uses measured ML Kit line confidence where supplied; unavailable confidence is explicitly unknown, never fabricated. Exposure/geometry checks gate suggestions; manual verification remains mandatory. Real labeled field calibration remains outstanding and metadata explicitly says confidence is uncalibrated. |
| 16 OCR parsing | Center-region geometry, minimum mark height, conflicting candidates, exposure and engine-confidence gates; normalized orientation and station/box/engine provenance retained end to end. Raw OCR preserved; ambiguous suggestions require manual input. Five OCR quality tests pass; field-image acceptance remains. |
| 17 Camera | Controllers cleared on suspend/dispose, generation checks against stale initialization/capture, timers stopped, friendly retry state. Physical permission/lifecycle testing remains. |
| 18 Evidence retention | Copy to app support storage, unique retained paths, missing-media recovery errors, independent JSON/media acknowledgments. Android automatic backup disabled. Application-level media encryption and approved retention policy remain. |
| 19 Authentication | API bearer repository/provider is the system of record; unused Firebase login/provider/bootstrap dependencies removed. Firebase configuration retained only for existing admin hosting. |
| 20 Validation | Identifier/password/OTP validation, field-level dialog errors, eight-character minimum, six-digit OTP, request cooldown, busy states. |
| 21 Logout/deletion | Server acknowledgment required for deletion; revocation happens server-side. Confirmed logout clears device data, warns about pending records, and bounds server logout. Server blocks deleting survey owners to retain audit records. |
| 22 Branding | Existing repository logo used on mobile login. Final product/store branding/support-policy approval remains. |
| 23 Search/history | Debounce, actual Dio transport cancellation, stale-result rejection, server pagination/stable sorting, date/status controls and explicit local/server/error states. Cancellation has a dedicated regression test. |
| 24 Audit details | Full six-reading audit record, raw OCR/model/source/reviews/timestamps/sync state, photo expansion, in-app video playback and shared server PDF. Corrections require an actual reason; retries cannot overwrite later corrections. Physical sharing/playback checks remain. |
| 25 PDF | Synced reports use the shared server PDF, including particulars, evidence/provenance, reconciliation, metadata and immutable approval snapshots. Local reports are truthfully labeled and guarded against incomplete calculations. PDF bytes are validated before sharing. Client template approval and device share-sheet checks remain. |
| 26 Normal-user data | Server history scoped to owned/assigned-vessel records; owner/admin mutation protection; vessel history search/sort/status/date controls. Assignment/role policy is documented below. |
| 27 iOS identity | Development identity is explicit; production release/profile bundle ID comes from VESSEL_PRODUCTION_BUNDLE_ID and a build-phase gate rejects missing/example identities. Actual registered ID/provisioning and macOS archive validation remain. |
| 28 Privacy | In-app policy and public backend /privacy page, camera/photo usage strings, retained-device-data cleanup and release configuration checks implemented. Organization policy acceptance, store declarations, published deployment and physical permission review remain. |
| 29 Firebase isolation | Unused Firebase/Google auth paths and dependencies removed; dependency lock and generated plugins regenerated successfully. Hosting configuration retained for the admin. |
| 30 Tests | Full Flutter suite 32/32 and Laravel suite 29/29 pass; browser regression checks at three widths and CI checks added. Real camera/lifecycle, signed release and native share-sheet acceptance remain external checks. |

## Permissions and data policy implemented

- Administrator: account/role/approval/vessel/hydrostatic management and survey review; cannot remove own administrator access or delete own signed-in account.
- Normal account registration creates a normal user. Surveyor approval is controlled through administrator account management; pending/rejected surveyors cannot use protected APIs.
- A non-admin can read their own surveys and surveys of their assigned vessel, and can mutate only their own survey records. Submitted/approved deletion is admin-only. Approval cannot be forged through the general update endpoint.
- Confirmed device logout explicitly warns that local drafts/uploads/media will be cleared. Server survey audit records are retained; deleting their owner requires the administrator retention/deactivation process.

## Deployment / release follow-up

1. Back up the database and run the new backend migrations before deploying code that writes audit/approval fields.
2. Railway CORS variable deployment and live preflight checks are complete. Recheck authenticated production login/session/mutations with an administrator session after the remaining source deployment.
3. Deploy the maintained admin files and the matching copy under `backend/public/admin`. Firebase's public path now resolves to the actual sibling `web_admin` folder.
4. Compatible SDK setup, dependency resolution, generated outputs, full tests and Android debug APK compilation are complete. iOS archive requires macOS. Keep the configured SDK constraints.
5. Supply the registered Android/iOS identifiers and production signing/provisioning through secure release configuration. Android build: `-PproductionApplicationId=<registered ID>` plus ignored `android/key.properties` (see the example).
6. Obtain the approved report template, reconciliation approval, camera/OCR calibration samples and published privacy/retention policy; finish hardware/store acceptance tests.

## Reproduce completed checks

```text
node --test tools/test_admin_review.cjs
dart tools/test_mobile_core.dart
php tools/test_backend_calculator.php
npm install --prefix .review-tools --no-package-lock --no-save playwright
node tools/browser_review_smoke.cjs
```

Browser smoke checks use test API fixtures and the installed Chrome executable. They do not authenticate against or mutate production.

## Additional migration and deployment notes

- Deploy the Composer lock file with dependencies (`composer install --no-dev --optimize-autoloader`), then run `php artisan migrate --force`, `php artisan storage:link` where absent, and `php artisan optimize:clear` / `php artisan config:cache` in the deployed environment. Back up production first.
- Backend runtime requires PHP 8.4 and GD (now an explicit Composer platform requirement for report images), plus the extensions required by Laravel/Dompdf. CI enables GD, mbstring and DOM.
- New migrations include approval/audit fields, immutable approved report snapshots and observation extraction metadata. Mobile schema version 4 upgrades were tested from versions 1 and 3 without losing readings.
- Railway is connected. Only the user-approved CORS variable change has been deployed; no production database migrations or full application-source deployment were performed. Actual source is GitHub `s91915216-pixel/Surviwer`, main, root `/backend`, in project `intuitive-quietude` / production. Its other same-named service in `genuine-miracle` was left unchanged.
- Registered production IDs, signing secrets and client approvals were not found in the supplied project. Release gates deliberately require actual release configuration; development identifiers are not presented as registered store identities.
- Android verification corrected unsupported build versions: wrapper 9.3.1 with official SHA-256, AGP 9.1.1 and Kotlin 2.4.10 meet this Flutter SDK's minimum checks. Kotlin incremental caching is disabled to handle the Windows C:/E: source-root failure; Gradle memory limits are 4 GB / 1 GB metaspace. Isolated E: SDK/cache/temp storage avoided the initial C: disk-space failure. A retry resolved transient Windows JNI metadata file locks and produced the successful APK. Existing legacy Android DSL/plugin deprecation warnings remain.

## Source publication at PR preparation

- The production source repository was inspected at `s91915216-pixel/Surviwer`, main commit `9edd770`. The tested source changes are prepared in an isolated local branch `codex/client-review-fixes-20261220` under `.review-tools/deployment-checkout`.
- Source preparation excludes runtime files, credentials, APKs, dependency caches and formatting-only Dart changes. Removed Firebase authentication files and the old example-package activity are included as explicit removals. Staged source checks found no private/generated artifacts or whitespace errors.
- GitHub is connected and the source branch is published in [PR #1](https://github.com/s91915216-pixel/Surviwer/pull/1). At PR preparation, only the separately approved CORS environment fix was live. Full source rollout status is tracked in the PR and the delivered local status report; the APK requires the matching backend deployment. Firebase-hosted admin publishing remains separate from Railway's `/admin/` copy.
- Production uses a migration pre-deploy command and `/up` health check. A review-only admin can be provisioned by the CLI command using explicitly supplied, nonempty `REVIEW_QA_ADMIN_*` environment variables. Credentials are excluded from source and will be cleared from deployment configuration after provisioning.
- Railway refused the requested manual PostgreSQL backup because the workspace is not Pro. It listed zero existing volume backups; no backup was created and no plan upgrade was made. The four review migrations add tables/columns and do not delete existing records.
- The first cloud mobile analyzer run exposed an omitted logo asset; the existing local PNG was added to the source patch. No replacement artwork was generated.

## Separately supplied localhost screenshot

The screenshot points to the Next.js application at `E:/shubham/apps/web`, not the survey repository. Its live root layout was already updated during inspection to use root-level `suppressHydrationWarning`. Typecheck passed; clean Chrome and simulated extension-root attributes both returned HTTP 200 with no hydration/page errors. Existing concurrent changes in that application were preserved.
