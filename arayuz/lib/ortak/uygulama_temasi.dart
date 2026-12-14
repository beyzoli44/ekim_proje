import 'package:material_ui/material_ui.dart';

const zeminRengi = Color(0xFFF6F7F2);
const yesilRenk = Color(0xFF245A44);
const koyuYesilRenk = Color(0xFF123C32);
const acikYesilRenk = Color(0xFFDFEFE0);
const kenarlikRengi = Color(0xFFDDE4DA);
const uyariRengi = Color(0xFF885516);
const icerikBoslugu = EdgeInsets.fromLTRB(20, 8, 20, 24);

ThemeData uygulamaTemasi() {
  const renkler = ColorScheme.light(
    primary: yesilRenk,
    primaryContainer: acikYesilRenk,
    onPrimaryContainer: koyuYesilRenk,
    secondary: yesilRenk,
    secondaryContainer: acikYesilRenk,
    onSecondaryContainer: koyuYesilRenk,
    surface: Colors.white,
    onSurface: Color(0xFF192B22),
    onSurfaceVariant: Color(0xFF506257),
    outline: Color(0xFF718375),
    outlineVariant: kenarlikRengi,
    error: Color(0xFFA03C30),
    errorContainer: Color(0xFFFBE8E3),
    onErrorContainer: Color(0xFF7E2D23),
  );
  final tema = ThemeData(useMaterial3: true, colorScheme: renkler);
  final kose = BorderRadius.circular(14);
  final dugmeSekli = RoundedRectangleBorder(borderRadius: kose);
  final alanKenari = OutlineInputBorder(
    borderRadius: kose,
    borderSide: const BorderSide(color: kenarlikRengi),
  );

  return tema.copyWith(
    scaffoldBackgroundColor: zeminRengi,
    textTheme: tema.textTheme.copyWith(
      headlineLarge: tema.textTheme.headlineLarge?.copyWith(
        fontSize: 38,
        height: 1.06,
        letterSpacing: -1.6,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: tema.textTheme.headlineSmall?.copyWith(
        letterSpacing: -.5,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: tema.textTheme.titleLarge?.copyWith(
        letterSpacing: -.5,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: tema.textTheme.titleMedium?.copyWith(
        letterSpacing: -.2,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: tema.textTheme.bodyMedium?.copyWith(height: 1.4),
      labelLarge: tema.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: zeminRengi,
      foregroundColor: Color(0xFF192B22),
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      toolbarHeight: 58,
      centerTitle: false,
      titleSpacing: 20,
      actionsPadding: EdgeInsets.only(right: 12),
    ),
    cardTheme: CardThemeData(
      color: renkler.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: kenarlikRengi),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: renkler.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: alanKenari,
      enabledBorder: alanKenari,
      disabledBorder: alanKenari,
      focusedBorder: alanKenari.copyWith(
        borderSide: const BorderSide(color: yesilRenk, width: 2),
      ),
      prefixIconColor: renkler.onSurfaceVariant,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: dugmeSekli,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        side: const BorderSide(color: kenarlikRengi),
        shape: dugmeSekli,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: dugmeSekli,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        shape: dugmeSekli,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: kenarlikRengi,
      space: 1,
      thickness: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: renkler.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: koyuYesilRenk,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: dugmeSekli,
    ),
  );
}
