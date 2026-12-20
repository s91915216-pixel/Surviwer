# Android फोन पर जाँच — वास्तविक परिणाम

यह रिपोर्ट Vivo V2151 / Android 14 पर अलग `app.vesseldraftsurvey.mobile.qa` app की है। पहले से मौजूद `.dev` app को uninstall या उसका data clear नहीं किया गया। QA APK को update किया गया; सामान्य debug APK को फिर `.dev` application ID के साथ build किया गया है।

## फोन पर पास हुए checks

| जाँच | देखा गया परिणाम |
|---|---|
| खाली login | Username/email और password भरने का संदेश मिला। |
| गलत password | Live API ने invalid credentials का स्पष्ट संदेश दिया। |
| सही सामान्य account login | Dashboard, सही account name और USER role दिखे। |
| App update / cold launch के बाद session | Dashboard पर validated session वापस खुला। |
| Profile | अपने account की details खुलीं। कोई account/password edit नहीं किया। |
| Pending-sync screen | Empty queue, failed media entry, attempt count/error और successful retry सभी देखे। |
| Vessel search | No-match खाली state और “Ocean” matching result सही मिले। |
| अधूरे vessel पर Proceed | दोनों मौजूदा vessels में तीन mark distances खाली हैं; calculation रुका। उनकी production values नहीं बदलीं। |
| Camera permission/lifecycle | Controlled denied-permission state में error/Retry मिला। Background/resume पर auto-prompt नहीं आया; Retry → native Allow के बाद Ready हुआ। पहले से allowed camera भी Home से लौटकर Ready हुआ। |
| Gallery import और OCR reject | केवल अपनी QA logo fixture चुनी। Numeric mark न मिलने पर manual entry माँगी; कोई default reading नहीं भरी। यह numeric OCR accuracy का test नहीं है। |
| खाली reading | 0–30 m की finite reading माँगी गई। |
| Manual entry बिना कारण | Correction/manual-entry reason माँगा गया। बाद में छह clearly labeled synthetic QA readings कारण के साथ save कीं। |
| Input और labels की retest | Maximum draft / Lightship labels और छह-station hint सही दिखे; density 9 और negative cargo रोके गए। |
| Partial capture → process restart | पहले यह bug मिला था। Fix के बाद वही survey ID, FP reading और retained image बचीं; Continue saved draft से MP station खुला। |
| Missing station guard | केवल FP रहते पाँच stations Missing रहे और Calculate disabled था। |
| छह stations का UI flow | FP/MP/AP/FS/MS/AS की छह synthetic manual entries से calculation/summary खुलीं। यह field accuracy acceptance नहीं है। |
| पूरा offline save → restart | Wi-Fi/mobile data बंद करके save हुआ। छह readings, छह retained photos और 13 pending operations process बंद होने पर भी बचीं। Offline reopen पर PENDING_SYNC दिखा। मूल network settings वापस कीं। |
| Missing-photo failure/recovery | अपनी एक photo अस्थायी रूप से हटाकर retry किया। JSON acknowledgment checkpoint बचा, photo queue में error/attempt count के साथ रही। Original restore और Retry के बाद queue खाली और local survey submitted हुआ। |
| Server मिलान | छह station values, छह observations और छह correction reviews मिले। छह uploaded image hashes retained bytes से मेल खाए। |
| Original photo expansion | Server evidence photo अलग viewer में खुली और वापस details पर आए। |
| Video playback/replay | अपनी labeled synthetic MP4 server से phone पर चली। Final build में completion पर Play लौटा और replay शुरुआत से चला। Camera recording इसमें शामिल नहीं है। |
| Native approved PDF sharing | केवल QA record को test approval देकर share menu खोला। App के share cache में valid PDF (446,054 bytes) मिला। कोई recipient नहीं चुना और कोई file नहीं भेजी। |
| Logout | Warning दिखी; Cancel पर pending evidence बचा। Confirm पर केवल QA app की local tables/evidence साफ हुईं और login screen लौटी। |
| Account deletion | अलग disposable empty account को native app से delete किया। Server user list से वह हटा और उसकी अलग session /auth/me पर 401 मिली। मुख्य test user नहीं हटाया। |
| Privacy / OTP-reset local validation | Privacy page खुली; OTP और reset dialogs में खाली identifier रोका गया। कोई OTP request नहीं भेजी। |

## जाँच में मिले और source में सुधारे गए bugs

1. Ship particulars में maximum draft को Depth और lightship को Deadweight बताया जा रहा था। Labels/model properties अब अपने असली माप के अनुसार हैं। LOA गायब होने पर LBP को LOA बनाकर नहीं दिखाया जाता।
2. Survey form invalid density को चुपचाप default/clamp कर देता था। अब 0.990–1.040 t/m³ की finite density अनिवार्य है। Invalid/negative/non-finite B/L और shore cargo रोकते हैं; optional blank स्वीकार है।
3. Capture-order hint में चार stations थे; अब सभी छह stations सही क्रम में हैं।
4. Camera permission deny होने पर resume के कारण prompt दोबारा खुल सकता था। Final fix initialization को एक साथ दो बार शुरू होने से रोकता है; denial के बाद explicit Retry चाहिए। Failure पर endless loading spinner हटाया गया और failed controller dispose होता है।
5. Partial capture की observations बचती थीं, लेकिन complete draft checkpoint और resume UI नहीं थे। अब details पहले save होती हैं; हर reading/review/queue के साथ checkpoint atomic transaction में save होता है। Dashboard पर saved drafts और first missing station से resume है। Unfinished captures की child evidence parent submission तक local रहती है। Submitted/queued survey को capture checkpoint से downgrade नहीं कर सकते।
6. Narrow phone पर summary के लंबे reconciliation labels कट रहे थे। Labels/values wrap करते हैं; 320-pixel widget regression pass है। Final build में यह fix है; छह stations का पूरा physical summary flow इस layout-only change के बाद फिर नहीं दोहराया गया।
7. Video पूरा होने पर Pause icon अटक सकता था। Controls अब controller state सुनते हैं और completed clip replay करते समय शुरुआत पर जाते हैं। Final APK की physical retest pass है।

Final QA APK फोन में install है। सामान्य `.dev` APK भी final source से build हुआ है। पहले से installed `.dev` app को update/uninstall/clear-data नहीं किया गया।

## Automated/build verification

### Startup, header and recent-history follow-up

- Startup अब dedicated splash route से होता है। Saved session की जाँच के दौरान login form render नहीं होता; valid session सीधे dashboard और invalid/missing session login पर जाते हैं। Slow response, offline validity, role change और redirect rejection के regression tests पास हैं। Phone cold-start frames में splash के बाद saved-user dashboard देखा।
- Dashboard title left-aligned, चार icons समान size/spacing में हैं; DEBUG ribbon हटाई गई है। Computer पर `Vessel Survey QA - Live Android` mirror खोला गया है।
- Recent history में `per_page=10`, page/range controls, loading spinner, cancellation और search/sort पर page 1 reset है। Backend में `order_by=created_at` whitelisted है; पुराने clients का default survey-date sorting बना रहता है। नया survey बनाकर वापस आने पर dashboard refresh होता है।
- 21 clearly labeled `QA History Example … TEST ONLY` drafts user ID 4 के लिए रखे गए हैं। इनमें field readings/calculations नहीं हैं। पहले test records archive होने से list खाली थी; नए examples user के अनुरोध पर visible रखे गए हैं।
- Latest local suite: **46 Flutter tests; 34 Laravel tests / 156 assertions passed**. Latest analyzer में errors/warnings नहीं; 106 info/deprecation notices हैं। Android QA/dev artifacts बने हैं। Native pagination में 1–10, 11–20, 21 और spinner देखे गए; screenshots `.review-tools/device-debug/screens/s05-history-page-1.png`, `s06-history-loading.png`, `s07-history-page-2.png`, `s09-history-page-3.png` में हैं।
- GitHub/CI publication status handover PR/commit में देखें; device testing अपने आप store release नहीं है।

- Full Flutter suite: **37/37 tests passed** after the final source changes. इसमें disk reopen, audit/queue persistence, atomic rollback, input validation, summary layout और camera lifecycle regressions शामिल हैं।
- Android QA build and normal development build succeeded. Separate QA APK: `.review-tools/device-debug/app-qa-debug.apk`.
- Final analyzer: no errors or warnings; 101 info/deprecation notices remain. Output is in `.review-tools/device-debug/analyze-complete.txt`.
- QA package logs में इस run के अंत पर fatal/unhandled/RenderFlex errors नहीं मिले। यह सभी possible hardware/environment combinations का प्रमाण नहीं है।
- Earlier device-only follow-up के बाद GitHub connection फिर उपलब्ध हुई। Source publication/CI और deployment का latest outcome handover PR/commit में देखें।

## अभी किन checks को pass नहीं कह सकते

- **Production master data:** M.V. Federal Dart में 1,140 और MV Ocean Star में 29 hydrostatic rows हैं, लेकिन दोनों में `forward_mark_distance_m`, `mid_mark_distance_m`, `aft_mark_distance_m` खाली हैं। Approved booklet से सही offsets भरें; zero केवल confirmed zero होने पर दें। ये values अनुमान से नहीं भरी गईं।
- **Real camera numeric OCR / video recording / calibration:** उपयोगकर्ता ने camera को test mark की ओर रखने में असमर्थता बताई। इसलिए numeric camera capture, actual recorded evidence और real vessel/environment accuracy pending हैं। Playback में synthetic uploaded MP4 इस्तेमाल हुई।
- **Actual OTP/reset delivery:** reachable test inbox/mobile पर delivery और successful six-digit verification/reset नहीं हुए; reserved example.com QA accounts से delivery acceptance नहीं हो सकती।
- **Native mobile admin prototypes:** अलग `/admin` pages में static/demo data अभी source में मौजूद है; उन्हें live CRUD या production admin verification का pass नहीं माना गया। Authentication/role routing के automated tests pass हैं। Deployed Railway web-admin की पहले की live verification अलग है। इस run में उसका पूरा browser suite फिर नहीं दोहराया गया।
- iPhone/macOS archive, registered store IDs और release signing/provisioning।
- Client का PDF/reconciliation/branding और संगठन की privacy/retention policy approval; media encryption और backup-related outstanding items पहले की status report में हैं।
- Application-level retained-media encryption अभी implemented नहीं है; Railway built-in DB backup पहले current plan पर उपलब्ध नहीं था। इन्हें इस device run में पूरा नहीं किया गया।
- Production signed mobile/store release अभी नहीं बना है। Source publication और backend deployment की स्थिति handover PR/commit में अलग से दी गई है।

Full acceptance checklist: [CHECKLIST_HI.md](CHECKLIST_HI.md)। ऊपर के measured results को ही physical pass मानें।

अपना QA survey soft-delete/archive किया गया है। Audit policy के कारण उसका test vessel hard-delete नहीं किया गया; उसे `QA DEVICE TEST - ARCHIVED - DO NOT USE` नाम दिया और उसके calculation fields खाली करके future calculation बंद की। Audit/media records backend में policy के अनुसार retained हैं। External phone fixture/dumps हटे, अस्थायी missing photo restore हुई, network settings बहाल हुईं। किसी मौजूदा operational vessel/user/survey को edit/delete नहीं किया। मुख्य QA user ID 4 से app dashboard पर वापस छोड़ा है।

History follow-up में उसी test-only vessel को `QA HISTORY EXAMPLES - TEST ONLY` नाम देकर 21 empty QA drafts रखे गए हैं। उसके calculation fields अभी भी incomplete हैं, इसलिए वह operational calculations के लिए usable नहीं है। ये pagination examples अब जानबूझकर delete/archive नहीं किए गए हैं।


## Latest mobile history update — infinite scrolling
- Dashboard Recent Surveys and vessel History now load 10 surveys at a time, newest-created first.
- Initial requests show card-shaped animated skeletons. Further batches append below existing cards with a bottom spinner.
- Page numbers, ranges and previous/next buttons have been removed from both mobile lists.
- Search, filters, sort and refresh restart from the first batch; stale responses are ignored.
- Failed later batches preserve existing cards and offer a retry; duplicate survey IDs are not appended twice.
- Survey History and Details display a readable date instead of the API timestamp.
- Empty TEST ONLY examples intentionally contain no readings or calculated results.
- This section supersedes the earlier numbered-page mobile checks.

Validation: all 50 Flutter tests passed; GitHub web/backend/mobile checks passed; PR #2 merged as 91ee0efd3cdeb71da531232c8ecb81b57599e4a0. Railway deployment 882f29d5-d7e7-4715-bf79-1edfc9a998b2 succeeded; live API 10+10+1 sorting/validation passed and /up plus /admin/login.html returned HTTP 200. QA APK installed; normal development APK rebuilt separately.


## Client-points recheck follow-up

63 Flutter tests and 42 Laravel tests / 192 assertions passed. Browser regression passed at desktop/tablet/mobile widths, including busy-write Escape, inactivity wake-up expiry and evidence rendering. Profile picker/lifecycle/save safety, owned-photo replacement rollback/cleanup, OTP failure/status handling and API-backed native admin overview/lists were added. Native management actions open the Railway web admin; full native CRUD is not claimed. Previous synthetic device checks still do not prove real-camera/OCR recording accuracy. See REVIEW_FIX_STATUS.md for the current six blocked acceptance groups.

Focused retest: tap profile photo rapidly and cancel the picker; leave Profile while loading; reject invalid email/short password; use live admin lists and web management links; keep a financial save pending and press Escape; return to an expired browser tab; inspect evidence OCR/correction/reviewer fields and a missing-media message. A timed-out write must be checked by refreshing records before retrying.


Vessel setup message follow-up: live MV Ocean Star has 29 hydrostatic rows, LBP 222 m, LBM 220 m and lightship 7100 MT, but all three draft-mark offsets are null. LOA/breadth/maximum-draft display fields are also null. Required missing calculation fields are now listed on the ship screen and in the Proceed dialog; table absence is no longer implied when its rows are valid. Two focused model regressions verify missing versus explicitly supplied zero offsets. No master-data values were changed.


## Approved dataset reset and per-button request progress

User explicitly approved removing every Railway server ship, hydrostatic table, survey (including archived), reading and survey evidence while retaining users. The operator-only reset command requires the exact confirmation phrase and a matching fresh backup checksum. A protected export includes archived rows, vessel assignments and all survey-evidence files; credentials/tokens/profile photos are excluded and preserved. Changed data aborts reset. Repeating the same completed reset cannot remove newly created records. Evidence cleanup validates backed-up file content and is limited to the captured survey-evidence paths. Execution/live verification is recorded separately; code presence does not mean a reset has run.

API buttons now use shared in-button progress, reject repeated taps and restore on success/failure/disposal. Mobile coverage includes 20 screens/widgets and dashboard action tiles. Web coverage includes auth/reset, vessel/member save/delete, financial/recalculation dialogs, approval, PDF, CSV upload and refresh. Authoritative full vessel refresh clears deleted master-data cache while genuine offline fallback retains it.

Local validation: 71 Flutter suite tests plus two focused vessel-cache tests passed; Laravel 47 tests / 222 assertions passed; browser progress/validation/expiry/evidence/layout checks passed at three widths. The final connected-device run follows reset and reseeding with clearly labeled synthetic QA data. Real vessel measurements are not invented.
