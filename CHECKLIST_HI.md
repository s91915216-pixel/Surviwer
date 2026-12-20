# सुधारों की जाँच कैसे करें

असली Android फोन पर अब तक जाँचे गए और pending checks: [DEVICE_QA_RESULTS_HI.md](DEVICE_QA_RESULTS_HI.md)। नीचे की पूरी acceptance list को अपने-आप pass न समझें।

नए run में offline save/reopen/sync, missing-photo retry, partial draft resume, native PDF sharing, synthetic video playback और disposable account deletion पास हुए हैं। दोनों वास्तविक vessels में forward/mid/aft mark distances भरना बाकी है; बिना प्रमाणित values के calculation रोकना सही है। Real camera numeric capture/recording और actual OTP delivery अभी pending हैं।

नया startup/history build: saved user पर Splash → Dashboard, logged-out user पर Splash → Login देखें। Recent history में 10 records, spinner, `1–10 of 21` / `11–20 of 21` और Next/Previous जाँचें। QA account में 21 TEST ONLY draft examples रखे हैं। Source publication/CI की latest स्थिति handover PR/commit में देखें।

## पहले यह करें

1. नई Android APK इंस्टॉल करें। पुराने app का pending काम हो तो पहले sync करें; उसे बिना sync किए uninstall न करें।
2. Admin का नया पेज खोलें: `https://surviwer-production.up.railway.app/admin/login.html`। Browser में Ctrl+Shift+R करें। आपकी पसंद के अनुसार इसी Railway पते पर जाँच करनी है।
3. Mobile की जाँच दिए गए **सामान्य user** से और web admin की जाँच दिए गए **test admin** से करें। सामान्य user को admin में प्रवेश न मिलना सही परिणाम है। दोनों logins के password अलग हैं।
4. जाँच के लिए नया test survey बनाएँ। वास्तविक approved survey या दूसरे user का data बदलकर परीक्षण न करें।

## Mobile app

| क्या करना है | सही परिणाम |
|---|---|
| गलत password डालें, फिर सही password से login करें | गलत password पर स्पष्ट message; सही login पर app खुले। |
| सामान्य user से admin screen/deep link खोलें | Admin access न मिले। |
| Vessel चुनें और उसकी particulars/hydrostatic table देखें | उसी vessel का नाम/IMO और असली table दिखे। Data न होने पर calculation बंद रहे। |
| एक station की reading छोड़कर Calculate/Submit/PDF दबाएँ | Missing दिखे; अनुमानित reading अपने आप न भरे और आगे न बढ़े। |
| FP, FS, MP, MS, AP, AS की छह वास्तविक readings दर्ज/verify करें | सभी values ठीक उसी station पर रहें; zero को Missing न माना जाए। |
| धुँधली/अँधेरी फोटो या एक साथ कई numbers वाली फोटो लें | संदिग्ध suggestion अपने आप accepted न हो; manual verification माँगे। |
| Suggested reading बदलें | Correction का वास्तविक कारण माँगे और audit में वही कारण दिखे। |
| Camera खोलकर app background में भेजें, वापस आएँ; permission मना करके फिर अनुमति दें | App crash/freeze न हो; camera दोबारा खुले या स्पष्ट retry मिले। इसे असली phone पर जाँचें। |
| Internet बंद करके survey save करें; app बंद करके फिर खोलें | Saved readings और evidence रहें; pending status स्पष्ट दिखे। |
| Internet चालू करें; sync screen देखें | JSON, photo और video upload पूरे होने पर ही complete दिखे। Failure पर error/retry दिखे; data गायब न हो। |
| Sync के बाद server/admin पर वही survey खोलें | छह readings, correction reason, timestamps, photo/video और survey ID मिलें। |
| History में तेज़ typing, date/status filter और अगला page देखें | पुराने search का result नए search पर न चढ़े; filters सही काम करें। |
| Report खोलें और PDF share करें | सही vessel/readings/units/evidence आएँ; synced report server वाले report से मेल खाए। Phone का share menu खुले। |
| Pending काम रहते Logout दबाएँ | Local data हटने की स्पष्ट confirmation आए। पहले Cancel करके काम सुरक्षित रहने की जाँच करें। |
| Privacy page खोलें | Camera, evidence storage, sharing और deletion की जानकारी पढ़ सकें। |

## Web admin — administrator login आवश्यक

| क्या करना है | सही परिणाम |
|---|---|
| Login, refresh और logout करके वापस login करें | Browser में CORS/network-origin error न आए; logout के बाद protected page न खुले। |
| API server setting बदलकर save करें और page फिर खोलें | Saved setting रहे; गलत URL स्वीकार न हो। जाँच के बाद production API वापस चुनें। |
| Fleet में search और status filter साथ लगाएँ | दोनों filters साथ लागू हों; matching count और empty message सही आएँ। |
| Users & Surveyors में role/approval/vessel/base-port filters जाँचें | वही matching accounts दिखें; pending surveyor को approval दिए बिना protected access न मिले। |
| किसी test vessel की hydrostatic table खोलें/अपलोड करें | Draft के अनुसार sorted सभी rows दिखें; duplicate/invalid drafts पर error मिले। |
| Financial edit में negative/खाली/zero values आजमाएँ | Negative value पर field error मिले; Missing और zero अलग रहें। |
| Survey की photo/video खोलें; गलत/missing media वाला test record देखें | सही server की media खुले; unavailable media पर स्पष्ट message आए। |
| Reading correct करें, फिर report/approval देखें | पुराना calculation invalidate हो; वास्तविक density/deductables के साथ recalculation के बाद ही approval मिले। |
| Test survey approve करके PDF दोबारा खोलें | Approved snapshot स्थिर रहे; सीधे approved reading/financial data बदलना blocked हो। |
| CSV export करें | Values सही columns में हों; `=`, `+`, `-`, `@` से शुरू text spreadsheet formula न बने। |
| अपने admin account को delete/deactivate/demote करने या linked vessel/user को delete करने की कोशिश करें | कार्रवाई रोकी जाए और स्पष्ट कारण दिखे। सफल delete केवल disposable unlinked test record पर करें। |
| Dialog खोलकर Cancel/Escape करें; Tab से controls चलाएँ | बिना बदलाव dialog बंद हो; keyboard focus और field errors साफ दिखें। |
| Desktop, tablet और phone width पर pages खोलें | मुख्य page बाहर न निकले; चौड़ी tables अपने container में scroll हों। |

## PDF और quantity मिलान

- Mobile और admin पर एक ही synced survey का server PDF खोलें। Vessel/IMO, छह readings, calculation, evidence, review और units का मिलान करें।
- B/L excess (+)/short (−) = **Draft cargo − B/L cargo**। Shore discrepancy = **Shore cargo − Draft cargo**। अपनी वास्तविक quantities से signs जाँचें।
- Final report design, business thresholds, store signing और camera/OCR field accuracy के लिए client/device acceptance अभी भी अलग जाँच है।

## समस्या मिले तो यह लिखें

Screen का नाम, survey ID, किए गए steps, expected result, actual result और screenshot लिखें। Password, OTP या bearer token screenshot में शामिल न करें।

दिया गया test email reserved `example.com` domain पर है: password login की जाँच करें। Email OTP/password-reset delivery के लिए अपना वास्तविक registered mailbox उपयोग करें।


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
