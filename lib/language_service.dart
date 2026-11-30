import 'package:flutter/material.dart';

// Global language service - Uber-style, affects every page.
// Usage in any screen:
//   import 'services/language_service.dart';
//   Text(LanguageService.instance.tr('welcome'))
//   // or: Text('welcome'.tr)

class LanguageService extends ChangeNotifier {
  LanguageService._();
  static final LanguageService instance = LanguageService._();

  // Notifier so MaterialApp rebuilds without breaking pages.
  final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('en'));

  Locale get locale => localeNotifier.value;
  String get code => localeNotifier.value.languageCode;

  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'fr', 'name': 'Français'},
    {'code': 'es', 'name': 'Español'},
    {'code': 'pt', 'name': 'Português'},
    {'code': 'de', 'name': 'Deutsch'},
    {'code': 'ar', 'name': 'العربية'},
    {'code': 'zh', 'name': '中文'},
    {'code': 'hi', 'name': 'हिन्दी'},
    {'code': 'sw', 'name': 'Kiswahili'},
    {'code': 'tw', 'name': 'Twi'},
  ];

  static List<Locale> get supportedLocales =>
      supportedLanguages.map((e) => Locale(e['code']!)).toList();

  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.any((e) => e['code'] == code)) return;
    localeNotifier.value = Locale(code);
    notifyListeners();
  }

  String get languageName {
    return supportedLanguages.firstWhere(
      (e) => e['code'] == code,
      orElse: () => supportedLanguages.first,
    )['name']!;
  }

  // Central translations. Add keys here - every page uses same keys.
  static const Map<String, Map<String, String>> _t = {
    'en': {
      'welcome': 'Welcome',
      'home': 'Home',
      'book_nurse': 'Book a Nurse',
      'find_nurse': 'Find a Nurse',
      'profile': 'Profile',
      'settings': 'Settings',
      'language': 'Language',
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'search': 'Search',
      'book_now': 'Book Now',
      'continue': 'Continue',
      'save': 'Save',
      'cancel': 'Cancel',
      'next': 'Next',
      'back': 'Back',
      'name': 'Name',
      'phone': 'Phone',
      'email': 'Email',
      'password': 'Password',
      'dashboard': 'Dashboard',
      'nurses': 'Nurses',
      'clients': 'Clients',
      'bookings': 'Bookings',
      'messages': 'Messages',
      'notifications': 'Notifications',
    },
    'fr': {
      'welcome': 'Bienvenue',
      'home': 'Accueil',
      'book_nurse': 'Réserver une infirmière',
      'find_nurse': 'Trouver une infirmière',
      'profile': 'Profil',
      'settings': 'Paramètres',
      'language': 'Langue',
      'login': 'Connexion',
      'register': "S'inscrire",
      'logout': 'Déconnexion',
      'search': 'Rechercher',
      'book_now': 'Réserver',
      'continue': 'Continuer',
      'save': 'Enregistrer',
      'cancel': 'Annuler',
      'next': 'Suivant',
      'back': 'Retour',
      'name': 'Nom',
      'phone': 'Téléphone',
      'email': 'E-mail',
      'password': 'Mot de passe',
      'dashboard': 'Tableau de bord',
      'nurses': 'Infirmières',
      'clients': 'Clients',
      'bookings': 'Réservations',
      'messages': 'Messages',
      'notifications': 'Notifications',
    },
    'es': {
      'welcome': 'Bienvenido',
      'home': 'Inicio',
      'book_nurse': 'Reservar una enfermera',
      'find_nurse': 'Buscar una enfermera',
      'profile': 'Perfil',
      'settings': 'Configuración',
      'language': 'Idioma',
      'login': 'Iniciar sesión',
      'register': 'Registrarse',
      'logout': 'Cerrar sesión',
      'search': 'Buscar',
      'book_now': 'Reservar ahora',
      'continue': 'Continuar',
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'next': 'Siguiente',
      'back': 'Atrás',
      'name': 'Nombre',
      'phone': 'Teléfono',
      'email': 'Correo',
      'password': 'Contraseña',
      'dashboard': 'Panel',
      'nurses': 'Enfermeras',
      'clients': 'Clientes',
      'bookings': 'Reservas',
      'messages': 'Mensajes',
      'notifications': 'Notificaciones',
    },
    'pt': {
      'welcome': 'Bem-vindo',
      'home': 'Início',
      'book_nurse': 'Reservar uma enfermeira',
      'find_nurse': 'Encontrar uma enfermeira',
      'profile': 'Perfil',
      'settings': 'Configurações',
      'language': 'Idioma',
      'login': 'Entrar',
      'register': 'Registrar',
      'logout': 'Sair',
      'search': 'Pesquisar',
      'book_now': 'Reservar agora',
      'continue': 'Continuar',
      'save': 'Salvar',
      'cancel': 'Cancelar',
      'next': 'Próximo',
      'back': 'Voltar',
      'name': 'Nome',
      'phone': 'Telefone',
      'email': 'E-mail',
      'password': 'Senha',
      'dashboard': 'Painel',
      'nurses': 'Enfermeiras',
      'clients': 'Clientes',
      'bookings': 'Reservas',
      'messages': 'Mensagens',
      'notifications': 'Notificações',
    },
    'de': {
      'welcome': 'Willkommen',
      'home': 'Startseite',
      'book_nurse': 'Pflegekraft buchen',
      'find_nurse': 'Pflegekraft finden',
      'profile': 'Profil',
      'settings': 'Einstellungen',
      'language': 'Sprache',
      'login': 'Anmelden',
      'register': 'Registrieren',
      'logout': 'Abmelden',
      'search': 'Suchen',
      'book_now': 'Jetzt buchen',
      'continue': 'Weiter',
      'save': 'Speichern',
      'cancel': 'Abbrechen',
      'next': 'Weiter',
      'back': 'Zurück',
      'name': 'Name',
      'phone': 'Telefon',
      'email': 'E-Mail',
      'password': 'Passwort',
      'dashboard': 'Dashboard',
      'nurses': 'Pflegekräfte',
      'clients': 'Kunden',
      'bookings': 'Buchungen',
      'messages': 'Nachrichten',
      'notifications': 'Benachrichtigungen',
    },
    'ar': {
      'welcome': 'مرحباً',
      'home': 'الرئيسية',
      'book_nurse': 'احجز ممرضة',
      'find_nurse': 'ابحث عن ممرضة',
      'profile': 'الملف الشخصي',
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'login': 'تسجيل الدخول',
      'register': 'تسجيل',
      'logout': 'تسجيل الخروج',
      'search': 'بحث',
      'book_now': 'احجز الآن',
      'continue': 'متابعة',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'next': 'التالي',
      'back': 'رجوع',
      'name': 'الاسم',
      'phone': 'الهاتف',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'dashboard': 'لوحة التحكم',
      'nurses': 'الممرضات',
      'clients': 'العملاء',
      'bookings': 'الحجوزات',
      'messages': 'الرسائل',
      'notifications': 'الإشعارات',
    },
    'zh': {
      'welcome': '欢迎',
      'home': '首页',
      'book_nurse': '预约护士',
      'find_nurse': '查找护士',
      'profile': '个人资料',
      'settings': '设置',
      'language': '语言',
      'login': '登录',
      'register': '注册',
      'logout': '退出',
      'search': '搜索',
      'book_now': '立即预约',
      'continue': '继续',
      'save': '保存',
      'cancel': '取消',
      'next': '下一步',
      'back': '返回',
      'name': '姓名',
      'phone': '电话',
      'email': '邮箱',
      'password': '密码',
      'dashboard': '仪表板',
      'nurses': '护士',
      'clients': '客户',
      'bookings': '预约',
      'messages': '消息',
      'notifications': '通知',
    },
    'hi': {
      'welcome': 'स्वागत है',
      'home': 'होम',
      'book_nurse': 'नर्स बुक करें',
      'find_nurse': 'नर्स खोजें',
      'profile': 'प्रोफ़ाइल',
      'settings': 'सेटिंग्स',
      'language': 'भाषा',
      'login': 'लॉगिन',
      'register': 'रजिस्टर',
      'logout': 'लॉगआउट',
      'search': 'खोजें',
      'book_now': 'अभी बुक करें',
      'continue': 'जारी रखें',
      'save': 'सहेजें',
      'cancel': 'रद्द करें',
      'next': 'आगे',
      'back': 'पीछे',
      'name': 'नाम',
      'phone': 'फोन',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'dashboard': 'डैशबोर्ड',
      'nurses': 'नर्सें',
      'clients': 'क्लाइंट',
      'bookings': 'बुकिंग',
      'messages': 'संदेश',
      'notifications': 'सूचनाएं',
    },
    'sw': {
      'welcome': 'Karibu',
      'home': 'Nyumbani',
      'book_nurse': 'Weka Nafasi ya Muuguzi',
      'find_nurse': 'Tafuta Muuguzi',
      'profile': 'Wasifu',
      'settings': 'Mipangilio',
      'language': 'Lugha',
      'login': 'Ingia',
      'register': 'Jisajili',
      'logout': 'Toka',
      'search': 'Tafuta',
      'book_now': 'Weka Nafasi Sasa',
      'continue': 'Endelea',
      'save': 'Hifadhi',
      'cancel': 'Ghairi',
      'next': 'Ifuatayo',
      'back': 'Rudi',
      'name': 'Jina',
      'phone': 'Simu',
      'email': 'Barua pepe',
      'password': 'Nenosiri',
      'dashboard': 'Dashibodi',
      'nurses': 'Wauguzi',
      'clients': 'Wateja',
      'bookings': 'Nafasi',
      'messages': 'Ujumbe',
      'notifications': 'Arifa',
    },
    'tw': {
      'welcome': 'Maakye',
      'home': 'Fie',
      'book_nurse': 'Fa Nurse',
      'find_nurse': 'Hwehwɛ Nurse',
      'profile': 'Wo Ho',
      'settings': 'Nsiesie',
      'language': 'Kasa',
      'login': 'Kɔ Mu',
      'register': 'Kyerɛw Wo Din',
      'logout': 'Fi Mu',
      'search': 'Hwehwɛ',
      'book_now': 'Fa Seesei',
      'continue': 'Kɔ So',
      'save': 'Kora',
      'cancel': 'Gyae',
      'next': 'Edi So',
      'back': 'San Bra',
      'name': 'Din',
      'phone': 'Telefon',
      'email': 'Email',
      'password': 'Password',
      'dashboard': 'Dashboard',
      'nurses': 'Nurses',
      'clients': 'Clients',
      'bookings': 'Bookings',
      'messages': 'Nkrasɛm',
      'notifications': 'Nsɛm',
    },
  };

  String tr(String key) {
    final map = _t[code] ?? _t['en']!;
    return map[key] ?? _t['en']![key] ?? key;
  }

  // Translate any English text if it matches a key, otherwise return as-is.
  // This keeps pages working even if you didn't replace every Text yet.
  String translate(String text) {
    final en = _t['en']!;
    final entry = en.entries.where((e) => e.value.toLowerCase() == text.toLowerCase()).firstOrNull;
    if (entry != null) return tr(entry.key);
    return text;
  }
}

// Shortcut: 'welcome'.tr
extension TrExtension on String {
  String get tr => LanguageService.instance.tr(this);
}

// Widget that rebuilds on language change - wrap any screen content with this
// if you want instant update without restarting the page.
class LanguageBuilder extends StatelessWidget {
  final Widget Function(BuildContext context) builder;
  const LanguageBuilder({super.key, required this.builder});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LanguageService.instance.localeNotifier,
      builder: (context, _, __) => builder(context),
    );
  }
}

// Uber-style language selector dropdown - drop this anywhere
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LanguageService.instance.localeNotifier,
      builder: (context, locale, _) {
        return DropdownButton<String>(
          value: locale.languageCode,
          underline: const SizedBox(),
          icon: const Icon(Icons.language),
          items: LanguageService.supportedLanguages.map((l) {
            return DropdownMenuItem(value: l['code'], child: Text(l['name']!));
          }).toList(),
          onChanged: (v) {
            if (v != null) LanguageService.instance.setLanguage(v);
          },
        );
      },
    );
  }
}
