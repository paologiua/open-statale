import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/uni_event.dart';

void main() {
  const event = UniEvent(
    title: 'Laboratorio',
    registrationFrom: '12/10/2026',
    registrationTo: '09/11/2026',
  );

  RegistrationStatus? on(DateTime today) =>
      event.registrationStatus(today: today);

  test('includes the first and last day of the registrations', () {
    expect(on(DateTime(2026, 10, 11, 23)), RegistrationStatus.upcoming);
    expect(on(DateTime(2026, 10, 12)), RegistrationStatus.open);
    expect(on(DateTime(2026, 11, 9, 23)), RegistrationStatus.open);
    expect(on(DateTime(2026, 11, 10)), RegistrationStatus.closed);
  });

  test('has no status without a registration period', () {
    expect(const UniEvent(title: 'Seminario').registrationStatus(), isNull);
  });
}
