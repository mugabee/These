// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kinyarwanda (`rw`).
class AppLocalizationsRw extends AppLocalizations {
  AppLocalizationsRw([String locale = 'rw']) : super(locale);

  @override
  String get phoneTitle => 'Andika nimero ya telefoni yawe';

  @override
  String get phoneSubtitle => 'Turakoherereza kode y\'imibare 6 kuri SMS.';

  @override
  String get phoneFormatError =>
      'Andika nimero ya telefoni yo mu Rwanda, urugero 078 123 4567';

  @override
  String get sendCode => 'Ohereza kode';

  @override
  String get codeTitle => 'Andika kode';

  @override
  String codeSentTo(String phone) {
    return 'Twohereje kode y\'imibare 6 kuri $phone.';
  }

  @override
  String get continueButton => 'Komeza';

  @override
  String resendIn(int seconds) {
    return 'Wongere usabe kode mu masegonda $seconds';
  }

  @override
  String get resendCode => 'Ongera usabe kode';

  @override
  String get newCodeSent => 'Kode nshya iri mu nzira.';

  @override
  String get changePhone => 'Hindura nimero ya telefoni';

  @override
  String get errorNoConnection =>
      'Ntibishoboye kugera kuri seriveri. Reba interineti yawe hanyuma wongere ugerageze.';

  @override
  String get errorWrongCode =>
      'Iyo kode si yo cyangwa igihe cyayo cyarangiye. Yigenzure cyangwa usabe indi nshya.';

  @override
  String get errorTooManyTries =>
      'Wagerageje inshuro nyinshi. Tegereza iminota mike hanyuma wongere ugerageze.';

  @override
  String get errorSmsFailed => 'Ntitwashoboye kohereza SMS. Ongera ugerageze.';

  @override
  String get errorGeneric => 'Habaye ikibazo. Ongera ugerageze.';

  @override
  String get errorCouldNotSave =>
      'Ntibyabitswe. Reba interineti yawe hanyuma wongere ugerageze.';

  @override
  String get welcomeTitle => 'Murakaza neza kuri Twese!';

  @override
  String get welcomeSubtitle =>
      'Abandi bagenzi n\'abashoferi bazabona izina ryawe n\'ifoto yawe.';

  @override
  String get addPhotoOptional => 'Shyiraho ifoto (si ngombwa)';

  @override
  String get addPhoto => 'Shyiraho ifoto';

  @override
  String get changePhoto => 'Hindura ifoto';

  @override
  String get removePhoto => 'Kuraho';

  @override
  String get takePhoto => 'Fata ifoto';

  @override
  String get chooseFromGallery => 'Hitamo mu mafoto yawe';

  @override
  String get firstName => 'Izina';

  @override
  String get nameEmpty => 'Andika izina ryawe.';

  @override
  String get nameTooLong => 'Koresha inyuguti 50 cyangwa munsi yazo.';

  @override
  String get profileTitle => 'Umwirondoro';

  @override
  String get saveName => 'Bika izina';

  @override
  String get nameSaved => 'Izina ryabitswe';

  @override
  String get photoSaved => 'Ifoto yabitswe';

  @override
  String get photoRemoved => 'Ifoto yakuweho';

  @override
  String get language => 'Ururimi';

  @override
  String get signOut => 'Sohoka';

  @override
  String helloName(String name) {
    return 'Muraho, $name';
  }

  @override
  String get profileLoadError =>
      'Ntibyashobotse gufungura umwirondoro wawe. Reba interineti yawe.';

  @override
  String get tryAgain => 'Ongera ugerageze';

  @override
  String get driverCardTitle => 'Twara na Twese';

  @override
  String get driverCardBody =>
      'Sangiza abandi imyanya irimo ubusa mu modoka yawe, mugabane ikiguzi cy\'urugendo.';

  @override
  String get becomeDriver => 'Ba umushoferi';

  @override
  String get driverPendingTitle => 'Ubusabe bwoherejwe';

  @override
  String get driverPendingBody => 'Turimo kugenzura ibyangombwa byawe.';

  @override
  String get editApplication => 'Hindura ubusabe';

  @override
  String get driverApprovedTitle => 'Uri umushoferi wa Twese!';

  @override
  String get driverApprovedBody => 'Vuba aha uzashobora gutangaza ingendo.';

  @override
  String get driverRejectedTitle => 'Ubusabe bwawe ntibwemewe';

  @override
  String driverRejectedReason(String reason) {
    return 'Impamvu: $reason';
  }

  @override
  String get fixAndResend => 'Kosora wongere wohereze';

  @override
  String get documentsSection => '1. Ibyangombwa byawe';

  @override
  String get documentsPrivate =>
      'Abakozi ba Twese ni bo bonyine babona aya mafoto.';

  @override
  String get licenceNumber => 'Nimero y\'uruhushya rwo gutwara';

  @override
  String get nationalIdPhoto => 'Indangamuntu';

  @override
  String get licencePhoto => 'Uruhushya rwo gutwara';

  @override
  String get carSection => '2. Imodoka yawe';

  @override
  String get plate => 'Puraki';

  @override
  String get makeModel => 'Ubwoko bw\'imodoka';

  @override
  String get makeModelHint => 'Urugero: Toyota Corolla';

  @override
  String get colour => 'Ibara';

  @override
  String get passengerSeats => 'Imyanya y\'abagenzi';

  @override
  String get registrationPhoto =>
      'Ikarita y\'iyandikwa ry\'imodoka (carte jaune)';

  @override
  String get sendApplication => 'Ohereza ubusabe';

  @override
  String get fieldRequired => 'Uzuza aha.';

  @override
  String get licenceInvalid =>
      'Andika nimero nk\'uko yanditse ku ruhushya rwawe.';

  @override
  String get plateInvalid => 'Andika puraki nyayo, urugero RAB 123 C.';

  @override
  String get plateTaken => 'Iyi puraki isanzwe yanditse muri Twese.';

  @override
  String get photoRequired => 'Shyiraho iyi foto.';

  @override
  String get adminCardTitle => 'Ubusabe bw\'abashoferi';

  @override
  String adminWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ubusabe butegereje: $count',
      zero: 'Nta busabe butegereje',
    );
    return '$_temp0';
  }

  @override
  String get adminReview => 'Suzuma';

  @override
  String get adminNoPending => 'Nta busabe butegereje.';

  @override
  String adminSentAt(String time) {
    return 'Bwoherejwe $time';
  }

  @override
  String get adminNoCar => 'Nta modoka yongeweho';

  @override
  String get adminApprove => 'Emeza';

  @override
  String get adminReject => 'Anga';

  @override
  String adminApproveConfirm(String name) {
    return 'Wemeza $name nk\'umushoferi?';
  }

  @override
  String get adminRejectTitle => 'Kuki wanze ubu busabe?';

  @override
  String get adminRejectHint => 'Umushoferi azabona iyi mpamvu.';

  @override
  String get cancel => 'Reka';

  @override
  String adminApproved(String name) {
    return '$name ubu ni umushoferi.';
  }

  @override
  String get adminRejected => 'Ubusabe bwanzwe.';

  @override
  String get adminDocuments => 'Ibyangombwa';

  @override
  String get adminCar => 'Imodoka';

  @override
  String get adminOwnApplication =>
      'Ubu ni ubusabe bwawe. Undi muyobozi ni we ugomba kubusuzuma.';
}
