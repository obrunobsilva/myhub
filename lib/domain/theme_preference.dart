/// Preferência de tema escolhida pelo usuário.
enum ThemePreference {
  system('Automático'),
  light('Claro'),
  dark('Escuro');

  const ThemePreference(this.label);
  final String label;
}
