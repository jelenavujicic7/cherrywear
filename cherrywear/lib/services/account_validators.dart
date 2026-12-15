class AccountValidators {
  static final _email = RegExp(
    r"^[a-zA-Z0-9_%+'-]+(?:\.[a-zA-Z0-9_%+'-]+)*@"
    r'(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+'
    r'[a-zA-Z]{2,63}$',
  );

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Unesite e-mail adresu.';
    if (text.length > 254 || text.indexOf('@') > 64 || !_email.hasMatch(text)) {
      return 'Unesite ispravan e-mail, npr. ana@example.com.';
    }
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Unesite broj telefona.';
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    final format = RegExp(
      r'^\+?(?:[0-9]+|\([0-9]+\))(?:[ -]?(?:[0-9]+|\([0-9]+\)))*$',
    );
    if (digits.length < 8 || digits.length > 10) {
      return 'Broj telefona treba da ima 8 do 10 cifara.';
    }
    if (text.length > 40 || !format.hasMatch(text) || text.startsWith('+0')) {
      return 'Unesite broj u formatu 064 123 4567.';
    }
    return null;
  }
}
