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
}
