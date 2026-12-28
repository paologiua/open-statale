# openStatale

An unofficial app for students of the University of Milan (Università degli
Studi di Milano, "La Statale"). It brings the university's student services
together in one app for iOS and Android, built with Flutter.

> **openStatale is not an official app.** It is not made, endorsed or supported
> by the University of Milan. It uses the same web services students reach from
> the browser, signing in with your university account.

## Features

- **Home**: results waiting for you, fees to pay, upcoming exams, today's
  lessons and the exams you still have to take.
- **Career**: how far your degree is, what the next grades would do to your
  average, transcript and curriculum.
- **Exams**: exam sessions, registrations, receipts and results.
- **Lessons**: your timetable and the details of each course.
- **Libraries**: study room bookings.
- **Fees, notices and events**, plus your profile and personal data.
- **Services**: certificates, grants, Erasmus+ and career services in one list.
- Pages the app does not cover yet (payments, enrollments,
  certificates) open in a built-in
  web view, already signed in.

The interface is available in Italian, English and Spanish.

## Privacy

The app talks directly to the university's services: there is no openStatale
server in between, and your data stays on your device. The only other services
it reaches are the [StudentiUniMi](https://studentiunimi.it) API, for the
courses' Telegram groups, and Google reCAPTCHA, which the library booking
requires. Saving your password,
to stay signed in, is optional; when enabled, it is kept in the system keychain.

Problem reports are sent only when you tap "Invia", after reading exactly what
will be sent. They go through a small Cloudflare Worker
([`tool/report-worker`](tool/report-worker)) and become public issues of this
repository on GitHub. Technical details, if you attach them, are only what
the app itself writes: the kind of error, where in the code, the addresses
it called without their query strings and tokens, and how a page is built
without its text. They never include pages, answers, cookies or the
messages of other libraries. E-mail addresses, tax codes, phone numbers and
long numbers are removed from everything, and your name and student number
too once the app knows them (from the login on). What you write yourself is
sent as you write it: don't put personal data in it.

## Development

Requirements: Flutter (stable channel) with Dart 3.14 or later.

```sh
flutter pub get
dart run build_runner build -d   # generated code (Riverpod, models)
flutter run
```

Before opening a pull request, check that `flutter analyze` and `flutter test`
report no problems.

## License

Copyright 2025-2026 Paolo Giua. All rights reserved.

The code is public, but the project is not open source. You may read, modify and
run it only to propose contributions to this repository. Distributing it, reusing
it in other projects or using it for commercial purposes requires written
permission. The full text of the [license](LICENSE) prevails over this summary.

Dependencies and third-party materials remain subject to their own licenses:
the drawings are from [Open Doodles](https://www.opendoodles.com) by Pablo
Stanley (CC0), recoloured; the font is
[Figtree](https://github.com/erikdkennedy/figtree) (SIL Open Font License); the
icons are [Phosphor](https://phosphoricons.com) (MIT).

Contributions are welcome: read [CONTRIBUTING.md](CONTRIBUTING.md), which also
contains the Contributor License Agreement (CLA).
