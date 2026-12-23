import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';

/// The personal, contact and enrolment data of the student: a section of
/// the profile.
class PersonalDataSection extends StatelessWidget {
  const PersonalDataSection({super.key, required this.student});

  final StudentData student;

  @override
  Widget build(BuildContext context) {
    final ProfileData data = student.profile;
    final StudentStatus status = student.status;
    final degree = degreeParts(data.degree);
    final groups = [
      InfoTileGroup(
        label: 'Studente',
        entries: [
          InfoEntry(
            'Nome e cognome',
            personName(data.name),
            icon: AppIcons.user,
          ),
          InfoEntry(
            'Matricola',
            data.serialNumber,
            icon: AppIcons.personalData,
          ),
          InfoEntry(
            'Residenza',
            placeName(data.residence),
            icon: AppIcons.place,
          ),
          InfoEntry(
            'Domicilio',
            placeName(data.domicile),
            icon: AppIcons.place,
          ),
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
          InfoEntry(
            'Tipo di iscrizione',
            sentenceCase(data.entryType),
            icon: AppIcons.award,
          ),
          InfoEntry(
            'Ultimo anno di iscrizione',
            data.lastEnrolmentYear,
            icon: AppIcons.calendar,
          ),
          InfoEntry('Regime', switch (status.fullTime) {
            true => 'Tempo pieno',
            false => sentenceCase(status.partTime),
            null => '',
          }, icon: AppIcons.time),
          InfoEntry('Carta La Statale', switch (status.badgeActive) {
            true => 'Attiva',
            false => sentenceCase(status.badge),
            null => '',
          }, icon: AppIcons.badge),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in groups.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          Appear(index: i, child: group),
        ],
      ],
    );
  }
}
