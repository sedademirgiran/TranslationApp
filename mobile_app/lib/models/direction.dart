/// Arama yönü.
enum Direction {
  enTr('en', 'tr', 'EN → TR'),
  trEn('tr', 'en', 'TR → EN');

  const Direction(this.from, this.to, this.label);

  final String from;
  final String to;
  final String label;

  Direction get reversed => this == enTr ? trEn : enTr;

  static Direction fromName(String? name) =>
      Direction.values.firstWhere((d) => d.name == name, orElse: () => Direction.enTr);
}
