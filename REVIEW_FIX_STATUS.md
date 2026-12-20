# Client review — latest recheck status

Client की 23 web-admin और 30 mobile review items को दोबारा code और tests से मिलाया गया है। Code fixes और client/field/store acceptance अलग हैं; नीचे दिए blocked items को पूरा नहीं माना गया है। पहले के test counts को यह रिपोर्ट supersede करती है।

## इस recheck में सुधारे गए bugs

- Mobile profile: duplicate photo picker, unhandled picker errors, stale responses after leaving a screen, concurrent profile writes, missing email/password checks and default-vessel label refresh.
- Invalid cached server identity can no longer trigger cleanup of the current account's local survey data.
- Backend photo replacement preserves the old image on failed storage/database work; new files are account-scoped, arbitrary photo URL assignment is prohibited, and acknowledged account deletion cleans only owned profile files.
- OTP delivery failure returns an explicit service error and removes the failed challenge. Deactivated/unapproved accounts cannot obtain a new login token through an existing challenge; reset revokes old sessions.
- Web forms cannot close via Escape or submit twice during an in-flight save. API calls have bounded timeouts with refresh-before-retry guidance.
- Web inactivity expiry is checked on activity/focus/resume before its clock can be reset.
- Evidence cards expose OCR suggestion, final reading, raw OCR, source/model, correction reason, verifier and review time with escaped content and visible media failure feedback.
- Mobile administrator screens now show real API overview/lists. Editing, approval and other management operations open the maintained Railway web admin; standalone native CRUD forms are not provided. No demo survey measurements are shown.
- Survey sharing serializes requests and catches platform failures. Existing splash/header and 10-item infinite history/skeleton behavior remains.

## Verification

- Flutter: **63 tests passed**, including profile lifecycle/picker validation, account-cache preservation, live admin records/error states and prior capture/offline/session/history checks.
- Laravel: **42 tests / 192 assertions passed**, including photo rollback/ownership/cleanup and OTP expiry, attempts, delivery failure and reset revocation.
- Admin utility/syntax tests: **5 passed**.
- Browser regression: **1440 / 768 / 390 px passed**, including filters, role display, financial validation, keyboard Escape, busy dialog, inactivity expiry, evidence image/error/escaping and page overflow.
- Android/iOS release-configuration gates passed. This does not create a signed production release.
- Source/CI, deployment and this build's physical results are recorded in the handover and DEVICE_QA_RESULTS_HI.md. Earlier deployment evidence is not proof that a later unmerged edit is live.

## Web-admin points

| Review point | Implementation / remaining work |
|---|---|
| 1 CORS | Exact origins configured and live preflights verified. Authenticated normal/admin API calls and real browser admin login/logout passed. The selected admin host is now Railway's `/admin/login.html`. |
| 2 API setting | Login restores the saved API origin; login/reset validate HTTP(S), credentials, path/query/fragment. |
| 3–4 Media/PDF URLs | Shared API-host resolver, explicit media-origin allowlist, escaped report attributes/text. |
| 5 Delete safeguards | Accessible confirmation, self-deletion checks, server dependency checks including retained surveys, deletion audit table/service, success notification. Run migrations before using these endpoints. |
| 6 Financial edits | Dedicated form, required nonnegative finite MT values, missing versus zero handling, inline field/server errors. |
| 7 Dashboard | Loading/empty colspans are seven. |
| 8–9 Hydrostatics | Sort loaded data, reject duplicate drafts, validate upload values, render all rows in a horizontally scrollable table with total row count. |
| 10 Fleet filters | Search/status compose; matching count and no-match message. |
| 11 Zero readings | Null/empty handling preserves zero in inspector/export/report paths. |
| 12 Logout | Local credentials clear immediately; bounded background revocation and redirect. |
| 13–14 Roles/session | Roles and approval status displayed, admin-only API routes retained, pending surveyors blocked, configurable inactivity warning/expiry and consistent 401/403 handling. Expiry is checked before wake-up activity can reset the idle clock; focus/visibility changes also recheck it. |
| 15 CSV | Every cell goes through formula protection and CSV quoting; regression tests added. |
| 16–17 Members | Users & Surveyors naming; search, role, base port, assigned vessel, approval, active/recent filters. Surveyor approval is separate from normal registration. |
| 18 Dialogs | Native alert/confirm/prompt flows replaced with shared notifications and form/confirmation dialogs. Native dialog focus handling retained. Escape/cancel and duplicate submits are blocked while a save is pending; API calls have a bounded timeout and advise refreshing before retrying an uncertain mutation. |
| 19 Responsive tables | Browser tests at desktop/tablet/mobile; dashboard/member overflow found and corrected. |
| 20 Evidence | Validated photo/video previews and original links; station/final reading/time/reviewer/low-confidence or missing states, and explicit media-load errors. Browser image preview, API-host resolution, failed video feedback and escaped OCR/review metadata are retested; native photo/video playback was previously verified with synthetic QA evidence. |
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
| 17 Camera | Controllers cleared on suspend/dispose, generation checks against stale initialization/capture, timers stopped, friendly retry state. Physical deny/retry/resume checks passed; real numeric camera capture and recording remain unverified. |
| 18 Evidence retention | App support storage, unique paths, explicit missing-media recovery and independent JSON/media acknowledgments. Server media now uses a 500 MB persistent volume; uploaded image bytes survived a real redeploy. Android automatic backup disabled. Application-level media encryption and organization retention-policy approval remain separate. |
| 19 Authentication | API bearer repository/provider is the system of record; unused Firebase login/provider/bootstrap dependencies removed. Firebase configuration retained only for existing admin hosting. |
| 20 Validation | Identifier/password/OTP validation, field-level dialog errors, eight-character minimum, six-digit OTP, request cooldown, busy states. Profile email/password are validated locally. Expired/attempt-limited OTPs, inactive-account sign-in, failed delivery cleanup and reset-session revocation have regression coverage. |
| 21 Logout/deletion | Server acknowledgment required for deletion; revocation happens server-side. Confirmed logout clears device data, warns about pending records, and bounds server logout. Server blocks deleting survey owners to retain audit records. Profile picker/save operations are serialized; late responses after disposal are ignored. Photo replacement commits the new owned file before cleaning the old one; failure rollback and owned-photo deletion are tested. |
| 22 Branding | Existing repository logo used on mobile login. Final product/store branding/support-policy approval remains. |
| 23 Search/history | Debounce, actual Dio transport cancellation, stale-result rejection, server pagination/stable sorting, date/status controls and explicit local/server/error states. Cancellation has a dedicated regression test. |
| 24 Audit details | Full six-reading audit record, raw OCR/model/source/reviews/timestamps/sync state, photo expansion, in-app video playback and shared server PDF. Corrections require an actual reason; retries cannot overwrite later corrections. Native photo expansion, synthetic-video replay and native PDF share-sheet checks passed. Share actions are serialized and platform failures are caught. |
| 25 PDF | Synced reports use the shared server PDF, including particulars, evidence/provenance, reconciliation, metadata and immutable approval snapshots. Local reports are truthfully labeled and guarded against incomplete calculations. PDF bytes are validated before sharing. Native PDF share-sheet check passed with a valid QA PDF. Client template approval remains. |
| 26 Normal-user data | Server history scoped to owned/assigned-vessel records; owner/admin mutation protection; vessel history search/sort/status/date controls. Assignment/role policy is documented below. |
| 27 iOS identity | Development identity is explicit; production release/profile bundle ID comes from VESSEL_PRODUCTION_BUNDLE_ID and a build-phase gate rejects missing/example identities. Actual registered ID/provisioning and macOS archive validation remain. |
| 28 Privacy | In-app policy and public backend /privacy page are deployed, with camera/photo usage strings and device cleanup. Organization policy acceptance, store declarations and physical permission review remain. |
| 29 Firebase isolation | Unused Firebase/Google auth paths and dependencies removed; dependency lock and generated plugins regenerated successfully. Hosting configuration retained for the admin. |
| 30 Tests | 63 Flutter tests and 42 Laravel tests / 192 assertions pass locally. Admin browser checks pass at 1440, 768 and 390 px. Real numeric camera/recording, deliverable OTP acceptance and signed store release remain external checks. |

## अभी blocked / acceptance बाकी

1. **वास्तविक vessel particulars:** दोनों operational vessels में forward/mid/aft draft-mark offsets खाली हैं। Approved booklet के verified values चाहिए; अनुमान या zero नहीं भरा गया। इनके बिना calculation block होना सही व्यवहार है।
2. **Real camera field acceptance:** numeric mark, actual camera-recorded video, lighting/stability/OCR calibration और vessel accuracy की जाँच बाकी है। Synthetic manual entries/playback को इसका pass नहीं माना गया है।
3. **Real OTP delivery:** code-path tests पास हैं; reachable authorized inbox/phone पर actual delivery और verification acceptance बाकी है। किसी real recipient को बिना स्पष्ट अनुमति code नहीं भेजा गया।
4. **Client approval:** final PDF layout/signatures, reconciliation rule/threshold labels, logo/store branding, support details और organization privacy/retention policy की स्वीकृति चाहिए। Shared server PDF और current formulas implemented हैं।
5. **Store release:** registered Android application ID/production keystore, registered iOS bundle/provisioning और macOS/iPhone archive/device validation चाहिए। Debug signing को release signing नहीं बनाया गया है।
6. **Media encryption / backup:** application-level retained-media encryption implemented नहीं है; document/organization retention acceptance बाकी है। Railway built-in backup पिछली जाँच में current plan पर उपलब्ध नहीं था। कोई plan upgrade या invented backup नहीं किया गया।

## Manual retest

Use [CHECKLIST_HI.md](CHECKLIST_HI.md) and [DEVICE_QA_RESULTS_HI.md](DEVICE_QA_RESULTS_HI.md). Retained `QA HISTORY EXAMPLES - TEST ONLY` drafts intentionally have no readings/calculations. Existing operational vessel/user/survey data was not changed for this recheck.


Vessel setup message follow-up: live MV Ocean Star has 29 hydrostatic rows, LBP 222 m, LBM 220 m and lightship 7100 MT, but all three draft-mark offsets are null. LOA/breadth/maximum-draft display fields are also null. Required missing calculation fields are now listed on the ship screen and in the Proceed dialog; table absence is no longer implied when its rows are valid. Two focused model regressions verify missing versus explicitly supplied zero offsets. No master-data values were changed.


## Approved dataset reset and per-button request progress

User explicitly approved removing every Railway server ship, hydrostatic table, survey (including archived), reading and survey evidence while retaining users. The operator-only reset command requires the exact confirmation phrase and a matching fresh backup checksum. A protected export includes archived rows, vessel assignments and all survey-evidence files; credentials/tokens/profile photos are excluded and preserved. Changed data aborts reset. Repeating the same completed reset cannot remove newly created records. Evidence cleanup validates backed-up file content and is limited to the captured survey-evidence paths. Execution/live verification is recorded separately; code presence does not mean a reset has run.

API buttons now use shared in-button progress, reject repeated taps and restore on success/failure/disposal. Mobile coverage includes 20 screens/widgets and dashboard action tiles. Web coverage includes auth/reset, vessel/member save/delete, financial/recalculation dialogs, approval, PDF, CSV upload and refresh. Authoritative full vessel refresh clears deleted master-data cache while genuine offline fallback retains it.

Local validation: 71 Flutter suite tests plus two focused vessel-cache tests passed; Laravel 47 tests / 222 assertions passed; browser progress/validation/expiry/evidence/layout checks passed at three widths. The final connected-device run follows reset and reseeding with clearly labeled synthetic QA data. Real vessel measurements are not invented.
