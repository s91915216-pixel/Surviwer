# Web Admin Project Review

## Executive Summary

The web admin has a solid visual foundation and is largely connected to live APIs. The main blockers are API/CORS configuration, incomplete media URL handling, weak destructive-action safeguards, and several workflow and data-calculation edge cases.

## Critical and High Priority

### 1. API CORS configuration is blocking browser authentication

**Finding**

The browser cannot call the production API from the deployed admin origin because the API response does not allow the requesting origin or required headers.

**Solution**

- Configure CORS on the API to allow the exact deployed admin origin.
- Allow `Authorization`, `Content-Type`, and `Accept` request headers.
- Allow required methods, including `GET`, `POST`, `PUT`, and `DELETE`.
- Test login, session verification, and all admin mutations from the production origin.

Relevant file: `js/auth.js`

### 2. Login server setting is not persisted

**Finding**

The login page always shows the production API URL even if an alternate API URL was previously selected and stored.

**Solution**

- Initialize the login API field using `VesselSurveyAuth.apiBase()`.
- Save and validate the server URL before login.
- Reject non-HTTP or non-HTTPS URLs.
- Keep only approved API origins if the application must not permit arbitrary server connections.

Relevant file: `login.html`

### 3. Survey media paths may load from the wrong host

**Finding**

Relative media paths such as `/storage/...` are opened relative to the web-admin host instead of the API host.

**Solution**

- Add a shared media URL resolver using `VesselSurveyAuth.apiBase()`.
- Accept only API-relative `/storage/...` paths and valid HTTP/HTTPS URLs.
- Use the resolver consistently for photo galleries, video playback, evidence downloads, and PDF reports.

Relevant file: `js/admin-data.js`

### 4. PDF evidence URLs are not safely encoded

**Finding**

Image and video source values are inserted into generated report HTML without complete attribute escaping.

**Solution**

- Validate media URLs before inserting them into report HTML.
- Escape all HTML attribute values and text content.
- Prefer server-generated PDFs or explicitly allowlisted media hosts.
- Remove direct user-controlled URLs from report markup.

Relevant file: `js/admin-data.js`

### 5. Delete actions have insufficient safeguards

**Finding**

Vessels, users, and surveys rely mainly on browser confirm dialogs. The interface does not expose dependency or usage checks or post-delete audit information.

**Solution**

- Replace browser confirmation dialogs with structured confirmation modals.
- Prevent deleting the currently signed-in administrator.
- Prevent deletion of vessels or users with active survey dependencies, or require an explicit reassignment/retention flow.
- Add server-side authorization and dependency checks.
- Record deletion actions in an audit log.
- Use final confirmation text when the delete affects many or dependent records.

Relevant files: `fleet.html`, `surveyors.html`, `js/admin-data.js`

### 6. Financial figure editing has weak validation

**Finding**

The B/L and shore-scale prompts accept negative values and arbitrary input, including `NaN`.

**Solution**

- Replace prompts with a dedicated financial-edit modal.
- Validate both values as finite numbers greater than or equal to zero.
- Clearly label units and distinguish missing values from zero.
- Prevent submission without both values if reconciliation requires them.
- Show server validation errors next to the relevant fields.

Relevant file: `js/admin-data.js`

## Functional Bugs

### 7. Dashboard empty/loading rows use the wrong colspan

**Finding**

Dashboard loading and empty rows use `colspan="8"` while the table has seven columns.

**Solution**

Change the loading and empty-state colspans to `7`.

Relevant file: `index.html`

### 8. Hydrostatic interpolation assumes API points are sorted

**Finding**

Interpolation and range checks are incorrect if the API returns hydrostatic points in an unsorted order.

**Solution**

- Sort hydrostatic points by `draft_m` immediately after loading.
- Sort the uploaded CSV before submission.
- Reject duplicate draft values on the server and in the client.
- Verify interpolation for lower-bound, upper-bound, and between-point cases.

Relevant file: `stability.html`

### 9. The stability preview silently limits data

**Finding**

Only the first 60 hydrostatic points are rendered, so the preview does not indicate whether data is truncated.

**Solution**

- Display a clear row count and truncation notice.
- Add pagination or a scrollable table.
- Do not allow preview-only behavior to imply the complete dataset was uploaded or saved.

Relevant file: `stability.html`

### 10. Fleet search and status filters do not compose

**Finding**

Fleet search and status filtering are separate behaviors and can replace or ignore each other.

**Solution**

- Combine search text, status, and future filters in one filtering function.
- Apply all active filters together.
- Update result counts to reflect the filtered dataset.
- Show a clear empty state when no rows match.

Relevant file: `fleet.html`

### 11. Zero draft readings display blank values

**Finding**

The survey inspector uses truthy/falsy handling for draft readings, so a valid reading of `0` is replaced with an empty string.

**Solution**

Use explicit null and undefined checks for every station:

- If a reading is `null`, `undefined`, or empty text, display `—`.
- Preserve a valid zero reading.
- Use the same rule in list views, detail views, CSV export, and PDF reports.

Relevant file: `js/admin-data.js`

### 12. Logout may appear to hang

**Finding**

Logout waits for the API response before clearing session storage and redirecting.

**Solution**

- Clear local credentials immediately.
- Redirect the browser to the login page.
- Perform server logout in the background with a short timeout.
- Avoid showing the authenticated shell after logout.

Relevant file: `js/auth.js`

## Security and Access Control

### 13. User roles are not clearly represented

**Finding**

The member management table does not show role, approval status, or account ownership.

**Solution**

- Display role separately for surveyor, user, and administrator accounts.
- Add approval and inactive-state indicators.
- Restrict role changes and account creation to administrators.
- Prevent normal users from reaching admin-only pages by both UI and API authorization.

Relevant file: `surveyors.html`

### 14. No visible session timeout or inactivity policy

**Finding**

The application checks the session on navigation/startup but does not show inactivity or session expiry behavior.

**Solution**

- Add consistent 401/403 session handling.
- Add refresh-token or reauthentication behavior if supported.
- Add an inactivity warning and configurable inactivity timeout.
- Clear credentials and redirect to login after expiry.

Relevant file: `js/auth.js`

### 15. CSV export formula-injection protection needs broader coverage

**Finding**

The export applies formula-prefix protection inconsistently to some fields.

**Solution**

- Apply formula protection to every text and computed export field.
- Escape commas, quotes, line breaks, and spreadsheet formula prefixes.
- Add automated CSV regression tests for vessel names, ports, IDs, statuses, and malicious spreadsheet strings.
- Prefer server-generated exports for large datasets.

Relevant file: `js/admin-data.js`

## User Experience and Product Improvements

### 16. Rename “Surveyors” to “Users and Surveyors”

**Finding**

The module manages normal users and administrators as well as surveyors.

**Solution**

- Rename navigation and page headings to `Users & Surveyors`.
- Separate surveyor approval workflows from normal account registration.
- Define the allowed roles and approval requirements in product documentation.

Relevant file: `surveyors.html`

### 17. Add role and vessel assignment filters

**Finding**

Member management has only status and recent-activity filters.

**Solution**

Add filters for role, base port, assigned vessel, approval state, and recent activity. Combine them with text search and show filtered counts.

Relevant file: `surveyors.html`

### 18. Replace native alert, confirm, and prompt dialogs

**Finding**

Validation and destructive workflows use browser-native dialogs that are inconsistent and difficult to operate on mobile.

**Solution**

- Use accessible confirmation modals.
- Use an accessible form modal for financial edits.
- Show inline validation messages.
- Display persistent success, warning, and error notifications.
- Ensure modals trap focus, support Escape, and restore focus after closing.

Relevant files: `fleet.html`, `surveyors.html`, `stability.html`, `js/admin-data.js`

### 19. Verify mobile table behavior

**Finding**

Login is responsive, but operational tables and master-detail views may clip or become difficult to use on small screens.

**Solution**

- Add verified horizontal scrolling for wide tables or switch to responsive cards.
- Keep primary actions visible.
- Test desktop, tablet, and mobile widths.
- Add sticky headers only where they improve navigation.

Relevant files: `css/index.css`, `css/fleet.css`, `css/surveyors.css`, `css/surveys.css`, `css/stability.css`

### 20. Improve survey evidence usability

**Finding**

Evidence cards provide limited preview and metadata.

**Solution**

- Add thumbnails and video previews.
- Add a full-size media viewer.
- Show station, OCR suggestion, final reading, confidence, capture time, and verifier.
- Allow downloading originals where permissions permit.
- Mark missing, unreadable, or low-confidence evidence explicitly.

Relevant file: `js/admin-data.js`

### 21. Clarify reconciliation terminology

**Finding**

The meaning of Target, B/L cargo, draft-survey cargo, shore-scale cargo, and short/excess lift is not formally defined in the UI.

**Solution**

- Publish a reconciliation rule for each value:
  - Short/excess lift = target - B/L or draft-survey cargo - B/L, based on the approved business rule.
  - Shore discrepancy = shore scale - draft-survey cargo.
- Document signs and units next to the figures.
- Obtain stakeholder approval before finalizing report labels or thresholds.
- Add automated tests for positive, negative, and zero discrepancy results.

Relevant file: `js/admin-data.js`

### 22. PDF reports need an approved template

**Finding**

PDF reports rely on a browser print window and do not provide consistent headers, pagination, signatures, or evidence layout.

**Solution**

- Obtain the final approved report template.
- Use server rendering or a controlled print library.
- Include vessel particulars, six readings, calculations, reconciliation, evidence, signatures, approval state, calculation version, and generation metadata.
- Control page breaks and media sizing.
- Test printable and digital output in supported browsers.

Relevant file: `js/admin-data.js`

### 23. Offline behavior needs a product decision

**Finding**

The interface uses offline/sync language and a status indicator, but no clear offline workflow or synchronization package is visible.

**Solution**

- Remove offline terminology if local caching is not implemented.
- If offline mode is required, define cached data, conflict resolution, security, synchronization, and retention rules.
- Replace status text with clear server connection and last-synchronized information.
- Disallow sensitive offline storage unless encryption and retention requirements are met.

Relevant files: `js/auth.js`, `js/admin-shell.js`

## Accessibility Findings

- Survey cards are clickable `div` elements and need keyboard semantics.
- Some SVG icons lack meaningful hidden semantics.
- Several status messages rely on visual color alone.
- Tables and loading/empty states need accessible live-region or status treatment.
- Native alerts and prompts do not provide suitable structured form feedback.
- Add a visible focus style to every keyboard-accessible control and test the complete workflow using keyboard navigation.

## Recommended Delivery Sequence

1. Fix CORS and API-origin configuration.
2. Fix media URL resolution and PDF/CSV data handling.
3. Add validation and server-side destructive-action safeguards.
4. Fix hydrostatic interpolation and dashboard table correctness.
5. Implement combined filters and role/assigned-vessel views.
6. Replace prompts and native dialogs with accessible admin modals.
7. Establish approved reconciliation rules and the PDF report template.
