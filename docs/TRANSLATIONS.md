# Twese translations (Kinyarwanda ↔ English)

The app speaks **Kinyarwanda** (the default) and **English**. Every text shown to users lives in two files:

- `app/lib/l10n/app_en.arb` (English)
- `app/lib/l10n/app_rw.arb` (Kinyarwanda)

## For the reviewer

Please read the Kinyarwanda column and check that each text is natural and correct.
The 54 rows marked **⚠️ please check** are the ones we are least sure about, so start with those.

To suggest a fix, write it in the last column (or send a message). Words in `{curly braces}`, like `{phone}` or `{name}`, are filled in by the app; keep them exactly as they are.

Once a text is confirmed, the developer removes its `TODO(rw)` note in `app_rw.arb`.

| Key | English | Kinyarwanda | Status / fix |
|---|---|---|---|
| `phoneTitle` | Enter your phone number | Andika nimero ya telefoni yawe |  |
| `phoneSubtitle` | We will send you a 6-digit code by SMS. | Turakoherereza kode y'imibare 6 kuri SMS. | ⚠️ please check |
| `phoneFormatError` | Enter a Rwandan mobile number, for example 078 123 4567 | Andika nimero ya telefoni yo mu Rwanda, urugero 078 123 4567 | ⚠️ please check |
| `sendCode` | Send code | Ohereza kode |  |
| `codeTitle` | Enter the code | Andika kode |  |
| `codeSentTo` | We sent a 6-digit code to {phone}. | Twohereje kode y'imibare 6 kuri {phone}. | ⚠️ please check |
| `continueButton` | Continue | Komeza |  |
| `resendIn` | Resend code in {seconds} s | Wongere usabe kode mu masegonda {seconds} | ⚠️ please check |
| `resendCode` | Resend code | Ongera usabe kode | ⚠️ please check |
| `newCodeSent` | A new code is on its way. | Kode nshya iri mu nzira. | ⚠️ please check |
| `changePhone` | Change phone number | Hindura nimero ya telefoni |  |
| `errorNoConnection` | Cannot reach the server. Check your internet connection and try again. | Ntibishoboye kugera kuri seriveri. Reba interineti yawe hanyuma wongere ugerageze. | ⚠️ please check |
| `errorWrongCode` | That code is wrong or has expired. Check it or ask for a new one. | Iyo kode si yo cyangwa igihe cyayo cyarangiye. Yigenzure cyangwa usabe indi nshya. | ⚠️ please check |
| `errorTooManyTries` | Too many tries. Please wait a few minutes and try again. | Wagerageje inshuro nyinshi. Tegereza iminota mike hanyuma wongere ugerageze. | ⚠️ please check |
| `errorSmsFailed` | We could not send the SMS. Please try again. | Ntitwashoboye kohereza SMS. Ongera ugerageze. |  |
| `errorGeneric` | Something went wrong. Please try again. | Habaye ikibazo. Ongera ugerageze. |  |
| `errorCouldNotSave` | Could not save. Check your connection and try again. | Ntibyabitswe. Reba interineti yawe hanyuma wongere ugerageze. | ⚠️ please check |
| `welcomeTitle` | Welcome to Twese! | Murakaza neza kuri Twese! |  |
| `welcomeSubtitle` | Other riders and drivers will see your first name and photo. | Abandi bagenzi n'abashoferi bazabona izina ryawe n'ifoto yawe. | ⚠️ please check |
| `addPhotoOptional` | Add a photo (optional) | Shyiraho ifoto (si ngombwa) | ⚠️ please check |
| `addPhoto` | Add photo | Shyiraho ifoto |  |
| `changePhoto` | Change photo | Hindura ifoto |  |
| `removePhoto` | Remove | Kuraho |  |
| `takePhoto` | Take a photo | Fata ifoto |  |
| `chooseFromGallery` | Choose from gallery | Hitamo mu mafoto yawe | ⚠️ please check |
| `firstName` | First name | Izina | ⚠️ please check — means 'first name' (not surname) |
| `nameEmpty` | Please enter your first name. | Andika izina ryawe. |  |
| `nameTooLong` | Please use 50 characters or fewer. | Koresha inyuguti 50 cyangwa munsi yazo. | ⚠️ please check |
| `profileTitle` | Profile | Umwirondoro | ⚠️ please check — the user's profile page |
| `saveName` | Save name | Bika izina |  |
| `nameSaved` | Name saved | Izina ryabitswe |  |
| `photoSaved` | Photo saved | Ifoto yabitswe |  |
| `photoRemoved` | Photo removed | Ifoto yakuweho |  |
| `language` | Language | Ururimi |  |
| `signOut` | Sign out | Sohoka | ⚠️ please check — means 'log out of the app' |
| `helloName` | Hello, {name} | Muraho, {name} |  |
| `profileLoadError` | Could not load your profile. Check your connection. | Ntibyashobotse gufungura umwirondoro wawe. Reba interineti yawe. | ⚠️ please check |
| `tryAgain` | Try again | Ongera ugerageze |  |
| `driverCardTitle` | Drive with Twese | Twara na Twese | ⚠️ please check |
| `driverCardBody` | Share the empty seats in your car and split the cost of your trips. | Sangiza abandi imyanya irimo ubusa mu modoka yawe, mugabane ikiguzi cy'urugendo. | ⚠️ please check |
| `becomeDriver` | Become a driver | Ba umushoferi | ⚠️ please check |
| `driverPendingTitle` | Application sent | Ubusabe bwoherejwe | ⚠️ please check |
| `driverPendingBody` | We are checking your documents. | Turimo kugenzura ibyangombwa byawe. | ⚠️ please check |
| `editApplication` | Edit application | Hindura ubusabe | ⚠️ please check |
| `driverApprovedTitle` | You are a Twese driver! | Uri umushoferi wa Twese! | ⚠️ please check |
| `driverApprovedBody` | Posting rides is coming soon. | Vuba aha uzashobora gutangaza ingendo. | ⚠️ please check |
| `driverRejectedTitle` | Your application was not approved | Ubusabe bwawe ntibwemewe | ⚠️ please check |
| `driverRejectedReason` | Reason: {reason} | Impamvu: {reason} |  |
| `fixAndResend` | Fix and send again | Kosora wongere wohereze | ⚠️ please check |
| `documentsSection` | 1. Your documents | 1. Ibyangombwa byawe |  |
| `documentsPrivate` | Only the Twese team can see these photos. | Abakozi ba Twese ni bo bonyine babona aya mafoto. | ⚠️ please check |
| `licenceNumber` | Driving licence number | Nimero y'uruhushya rwo gutwara | ⚠️ please check |
| `nationalIdPhoto` | National ID | Indangamuntu |  |
| `licencePhoto` | Driving licence | Uruhushya rwo gutwara |  |
| `carSection` | 2. Your car | 2. Imodoka yawe |  |
| `plate` | Plate number | Puraki | ⚠️ please check — the car's number plate |
| `makeModel` | Make and model | Ubwoko bw'imodoka | ⚠️ please check |
| `makeModelHint` | For example Toyota Corolla | Urugero: Toyota Corolla |  |
| `colour` | Colour | Ibara |  |
| `passengerSeats` | Seats for passengers | Imyanya y'abagenzi | ⚠️ please check |
| `registrationPhoto` | Registration card (carte jaune) | Ikarita y'iyandikwa ry'imodoka (carte jaune) | ⚠️ please check |
| `sendApplication` | Send application | Ohereza ubusabe |  |
| `fieldRequired` | Please fill this in. | Uzuza aha. | ⚠️ please check |
| `licenceInvalid` | Enter the number exactly as it is written on your licence. | Andika nimero nk'uko yanditse ku ruhushya rwawe. | ⚠️ please check |
| `plateInvalid` | Enter a valid plate number, for example RAB 123 C. | Andika puraki nyayo, urugero RAB 123 C. | ⚠️ please check |
| `plateTaken` | This plate is already registered with Twese. | Iyi puraki isanzwe yanditse muri Twese. | ⚠️ please check |
| `photoRequired` | Please add this photo. | Shyiraho iyi foto. | ⚠️ please check |
| `adminCardTitle` | Driver applications | Ubusabe bw'abashoferi | ⚠️ please check |
| `adminWaiting` | {count, plural, =0{No applications waiting} =1{1 application waiting} other{{count} applications waiting}} | {count, plural, =0{Nta busabe butegereje} other{Ubusabe butegereje: {count}}} | ⚠️ please check |
| `adminReview` | Review | Suzuma | ⚠️ please check |
| `adminNoPending` | No applications are waiting. | Nta busabe butegereje. | ⚠️ please check |
| `adminSentAt` | Sent {time} | Bwoherejwe {time} | ⚠️ please check |
| `adminNoCar` | No car added | Nta modoka yongeweho | ⚠️ please check |
| `adminApprove` | Approve | Emeza |  |
| `adminReject` | Reject | Anga | ⚠️ please check |
| `adminApproveConfirm` | Approve {name} as a driver? | Wemeza {name} nk'umushoferi? | ⚠️ please check |
| `adminRejectTitle` | Why are you rejecting this application? | Kuki wanze ubu busabe? | ⚠️ please check |
| `adminRejectHint` | The driver will see this reason. | Umushoferi azabona iyi mpamvu. | ⚠️ please check |
| `cancel` | Cancel | Reka | ⚠️ please check |
| `adminApproved` | {name} is now a driver. | {name} ubu ni umushoferi. | ⚠️ please check |
| `adminRejected` | Application rejected. | Ubusabe bwanzwe. | ⚠️ please check |
| `adminDocuments` | Documents | Ibyangombwa | ⚠️ please check |
| `adminCar` | Car | Imodoka |  |
| `adminOwnApplication` | This is your own application. Another admin must review it. | Ubu ni ubusabe bwawe. Undi muyobozi ni we ugomba kubusuzuma. | ⚠️ please check |

## For developers

- Add every new text to **both** files. A test (`app/test/language_test.dart`) fails if a text is missing from either one.
- In code, use `context.l10n.someKey` (see `app/lib/l10n/language.dart`), never a fixed English string.
- Flutter rebuilds the translation code (`app_localizations*.dart`) automatically on `flutter pub get` or any build.
- This table was made from the two ARB files. If you change them, update the table too.
