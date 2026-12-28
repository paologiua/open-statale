import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/controllers/theme_mode_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/fees/fees_section.dart';
import 'package:open_statale/features/profile/widgets/personal_data_section.dart';
import 'package:open_statale/features/services/services_section.dart';
import 'package:open_statale/features/lock/unlock_method_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/made_with_love.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// The sections of the profile.
enum ProfileSection {
  overview('Panoramica', AppIcons.profile),
  data('Dati', AppIcons.personalData),
  fees('Tasse', AppIcons.fees),
  services('Servizi', AppIcons.services);

  const ProfileSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The student's profile with their data, fees, services, help and the
/// logout, opened from the avatar on Home.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.initial = ProfileSection.overview});

  final ProfileSection initial;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late ProfileSection _section = widget.initial;

  void _open(ProfileSection section) => setState(() => _section = section);

  @override
  Widget build(BuildContext context) {
    final student = ref.watch(studentControllerProvider).value;
    final profile = student?.profile;
    final name = personName(profile?.name ?? '');
    final title = name.isEmpty ? 'Profilo' : name;
    return AppScaffold(
      body: SectionedPage(
        bar: BandBar(
          title: name.isEmpty ? '' : 'Profilo',
          scrolledTitle: title,
        ),
        band: IllustratedHero(
          color: context.colors.artLilac,
          title: title,
          message: [
            if (profile != null) degreeParts(profile.degree).name,
            // Short lines, to stay beside the drawing.
            if (profile != null) shortDegreeType(profile.degreeType),
            if (profile != null && profile.year > 0) '${profile.year}° anno',
          ].where((s) => s.isNotEmpty).join('\n'),
          drawing: AppDrawing.groovy,
          drawingWidth: 0.54,
          clearWidth: 0,
          clearHeight: 0.6,
        ),
        tabs: [
          for (final s in ProfileSection.values)
            SectionTab(
              label: s.label,
              icon: s.icon,
              count: s == ProfileSection.fees
                  ? student?.fees.items.where((f) => !f.isPaid).length ?? 0
                  : 0,
            ),
        ],
        index: _section.index,
        onChange: (i) => _open(ProfileSection.values[i]),
        onRefresh: () => refreshStudent(ref),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xl,
            AppSpacing.page,
            AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
          ),
          // The services don't depend on the student's data.
          child: _section == ProfileSection.services
              ? const ServicesSection()
              : StudentDataView(
                  loading: (_) => const _ProfileSkeleton(),
                  builder: (context, data) => switch (_section) {
                    ProfileSection.data => PersonalDataSection(student: data),
                    ProfileSection.fees => FeesSection(fees: data.fees),
                    _ => ProfileOverview(student: data),
                  },
                ),
        ),
      ),
    );
  }
}

/// The student number and what has no section of its own: the mailbox,
/// the card, the help, the theme, the lock and the logout.
class ProfileOverview extends ConsumerWidget {
  const ProfileOverview({super.key, required this.student});

  final StudentData student;

  static const prepaidCardUrl =
      'https://www.unimi.it/it/studiare/servizi-gli-studenti/badge-carta-la-statale/carta-flash-studio-la-statale';

  /// The student offices: InformaStudenti and their call center.
  static const helpUrl = 'https://www.unimi.it/it/node/359';

  static const _outside = AppIcon(
    AppIcons.link,
    size: 18,
    semanticLabel: 'Si apre fuori dall\'app',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final theme = AppChoice(
      options: [for (final mode in ThemeMode.values) _themeLabel(mode)],
      selected: (ref.watch(themeModeProvider).value ?? ThemeMode.system).index,
      onSelect: (i) =>
          ref.read(themeModeProvider.notifier).choose(ThemeMode.values[i]),
    );
    // It only guards the password kept by "Resta connesso".
    final lock = (ref.watch(rememberedProvider).value ?? false)
        ? ref.watch(appLockSettingProvider).value
        : null;
    void setLock(bool on) =>
        ref.read(appLockSettingProvider.notifier).setEnabled(on);
    final sections = <Widget>[
      if (student.profile.serialNumber.isNotEmpty)
        _SerialNumber(student.profile.serialNumber),
      AppTileGroup(
        label: 'Università',
        children: [
          AppTile(
            leading: AppIcon.tinted(AppIcons.mail, tint: colors.sky),
            title: 'Posta',
            subtitle: 'La tua casella di Ateneo su Outlook',
            trailing: _outside,
            onPress: () => openMailbox(context, ref),
          ),
        ],
      ),
      AppTileGroup(
        label: 'Carta La Statale',
        children: [
          AppTile(
            leading: AppIcon.tinted(AppIcons.badge, tint: colors.sun),
            title: 'Usala come prepagata',
            subtitle: 'Per ricevere borse e contributi',
            trailing: _outside,
            onPress: () => openLink(context, ref, prepaidCardUrl),
          ),
          AppTile(
            leading: AppIcon.tinted(AppIcons.closed, tint: colors.peach),
            title: 'Blocca la carta',
            subtitle: 'Se l\'hai persa o te l\'hanno rubata',
            onPress: () => _blockCard(context, ref),
          ),
        ],
      ),
      AppTileGroup(
        label: 'Aiuto',
        children: [
          AppTile(
            leading: AppIcon.tinted(AppIcons.assistance, tint: colors.violet),
            title: 'InformaStudenti',
            subtitle: 'Segreterie e call center',
            trailing: _outside,
            onPress: () => openLink(context, ref, helpUrl),
          ),
          AppTile(
            leading: AppIcon.tinted(AppIcons.report, tint: colors.peach),
            title: 'Segnala un problema',
            subtitle: 'Qualcosa non funziona nell\'app',
            onPress: () => Navigator.of(context).pushNamed('/report'),
          ),
        ],
      ),
      AppTileGroup(
        label: 'App',
        children: [
          AppTile(
            leading: AppIcon.tinted(AppIcons.theme, tint: colors.mint),
            title: 'Tema',
            subtitle: theme.current,
            onPress: () => showAppChoice(context, title: 'Tema', choice: theme),
          ),
          if (lock != null)
            AppTile(
              leading: AppIcon.tinted(lock.method.icon, tint: colors.sky),
              title: 'Blocco all\'ingresso',
              subtitle: 'Apri l\'app con ${lock.method.label}',
              // The row toggles: both would ask for the face twice.
              trailing: IgnorePointer(
                child: AppSwitch(
                  value: lock.enabled,
                  semanticLabel: 'Blocco all\'ingresso',
                  onChange: (_) {},
                ),
              ),
              onPress: () => setLock(!lock.enabled),
            ),
        ],
      ),
      AppButton(
        label: 'Esci',
        icon: AppIcons.logout,
        variant: AppButtonVariant.destructive,
        onPress: () {
          // Back to the shell, which shows the login once logged out.
          Navigator.of(context).popUntil((route) => route.isFirst);
          ref.read(authControllerProvider.notifier).logout();
        },
      ),
      const MadeWithLove(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          Appear(index: i, child: section),
        ],
      ],
    );
  }
}

String _themeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'Automatico',
  ThemeMode.light => 'Chiaro',
  ThemeMode.dark => 'Scuro',
};

/// The student number in large, to read out or copy.
class _SerialNumber extends StatefulWidget {
  const _SerialNumber(this.number);

  final String number;

  @override
  State<_SerialNumber> createState() => _SerialNumberState();
}

class _SerialNumberState extends State<_SerialNumber> {
  Timer? _copied;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.number));
    if (!mounted) return;
    _copied?.cancel();
    setState(
      () => _copied = Timer(
        const Duration(seconds: 2),
        () => setState(() => _copied = null),
      ),
    );
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText.caption('Matricola'),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText(widget.number, variant: AppTextVariant.metric),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Semantics(
        liveRegion: _copied != null,
        child: AppButton(
          label: _copied == null ? 'Copia' : 'Copiata',
          icon: _copied == null ? AppIcons.copy : AppIcons.added,
          variant: AppButtonVariant.outline,
          expand: false,
          onPress: _copy,
        ),
      ),
    ],
  );
}

/// Asks first: nobody has seen whether the university's page does.
Future<void> _blockCard(BuildContext context, WidgetRef ref) async {
  final confirmed = await showAppConfirmDialog(
    context: context,
    icon: AppIcons.closed,
    title: 'Bloccare la carta?',
    message:
        'Si apre il servizio di Ateneo che blocca la tua Carta La Statale. '
        'Continua solo se l\'hai persa o te l\'hanno rubata.',
    confirmLabel: 'Continua',
    destructive: true,
  );
  if (confirmed && context.mounted) {
    await ref
        .read(unimiWebOpenerProvider)
        .open(context, UnimiWebPage.blockCard);
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSkeleton(height: 56, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.xl),
      AppSkeleton(height: 160, radius: AppRadii.lg),
    ],
  );
}
