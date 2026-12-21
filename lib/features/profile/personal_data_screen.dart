import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';

class PersonalDataScreen extends StatelessWidget {
  const PersonalDataScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Dati personali'),
    body: StudentDataView(
      loading: (_) => const _ListSkeleton(),
      builder: (context, student) => _content(student),
    ),
  );

  Widget _content(StudentData student) {
    final ProfileData data = student.profile;
    final StudentStatus status = student.status;
    final degree = degreeParts(data.degree);
    final groups = [
      InfoTileGroup(
        label: 'Studente',
        entries: [
          InfoEntry(
            'Nome e cognome',
            titleCase(data.name),
            icon: AppIcons.user,
          ),
          InfoEntry(
            'Matricola',
            data.serialNumber,
            icon: AppIcons.personalData,
          ),
          InfoEntry('Residenza', data.residence, icon: AppIcons.place),
          InfoEntry('Domicilio', data.domicile, icon: AppIcons.place),
        ],
      ),
      InfoTileGroup(
        label: 'Iscrizione',
        entries: [
          InfoEntry(
            'Tipo di corso',
            degreeTypeLabel(data.degreeType),
            icon: AppIcons.school,
          ),
          InfoEntry('Corso', degree.name, icon: AppIcons.curriculum),
          if (degree.degreeClass.isNotEmpty)
            InfoEntry(
              'Classe di laurea',
              degree.degreeClass,
              icon: AppIcons.flag,
            ),
          if (degree.code.isNotEmpty)
            InfoEntry('Codice del corso', degree.code, icon: AppIcons.badge),
          InfoEntry(
            'Anno',
            data.year > 0 ? '${data.year}°' : '',
            icon: AppIcons.calendar,
          ),
          InfoEntry('Tipo di iscrizione', data.entryType, icon: AppIcons.award),
          InfoEntry(
            'Ultimo anno di iscrizione',
            data.lastEnrolmentYear,
            icon: AppIcons.calendar,
          ),
          InfoEntry('Regime', switch (status.fullTime) {
            true => 'Tempo pieno',
            false => status.partTime,
            null => '',
          }, icon: AppIcons.time),
          InfoEntry('Carta La Statale', switch (status.badgeActive) {
            true => 'Attiva',
            false => status.badge,
            null => '',
          }, icon: AppIcons.badge),
        ],
      ),
      InfoTileGroup(
        label: 'Contatti',
        entries: [
          InfoEntry('Email', data.email, icon: AppIcons.mail),
          InfoEntry('Cellulare', data.mobilePhoneNumber, icon: AppIcons.phone),
          InfoEntry(
            'Telefono (residenza)',
            data.residencePhoneNumber,
            icon: AppIcons.phone,
          ),
          InfoEntry(
            'Telefono (domicilio)',
            data.domicilePhoneNumber,
            icon: AppIcons.phone,
          ),
        ],
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      itemCount: groups.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xl),
      itemBuilder: (_, i) => Appear(index: i, child: groups[i]),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.md,
      AppSpacing.page,
      0,
    ),
    children: const [
      AppSkeleton(width: 100, height: 14),
      SizedBox(height: AppSpacing.sm),
      AppSkeleton(height: 260, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.xl),
      AppSkeleton(width: 100, height: 14),
      SizedBox(height: AppSpacing.sm),
      AppSkeleton(height: 200, radius: AppRadii.lg),
    ],
  );
}
