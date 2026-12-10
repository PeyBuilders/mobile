/// Dinero exacto en MXN: se guarda en centavos para no sumar con `double`.
class Money implements Comparable<Money> {
  const Money(this.cents);

  /// Número decimal del API (`15.50`).
  factory Money.fromJson(Object? value) => Money(((value as num) * 100).round());

  /// Texto ya validado; acepta coma o punto decimal.
  factory Money.parse(String text) => Money.fromJson(num.parse(text.trim().replaceAll(',', '.')));

  static const Money zero = Money(0);

  final int cents;

  num toJson() => cents / 100;

  /// Sin signo ni separadores, para precargar un campo: `15.50`.
  String get plain =>
      '${cents < 0 ? '-' : ''}${cents.abs() ~/ 100}.${(cents.abs() % 100).toString().padLeft(2, '0')}';

  Money operator +(Money other) => Money(cents + other.cents);

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'Money($plain)';
}
