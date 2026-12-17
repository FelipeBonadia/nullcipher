/// Texto bilíngue (pt/en) sem dependências, usado em dados e lógica pura.
class Bi {
  const Bi(this.pt, this.en);

  final String pt;
  final String en;

  String of(bool english) => english ? en : pt;
}
