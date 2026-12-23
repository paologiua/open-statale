import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/timetable.dart';

/// Words of a course name, in capitals and without accents, and the subject
/// they give away. A word matches from its start, a phrase anywhere. The
/// first match wins, so the more specific subjects come first.
const _words = <(List<String>, AppDuotoneIcon)>[
  (['BASI DI DATI', 'DATABASE', 'DATA MANAGEMENT'], SubjectIcons.databases),
  (['SICUREZZA', 'SECURITY', 'CRITTOGR', 'CRYPTO'], SubjectIcons.security),
  (
    [
      'INTELLIGENZA ARTIFICIALE',
      'ARTIFICIAL INTELLIGENCE',
      'MACHINE LEARNING',
      'APPRENDIMENTO AUTOMATICO',
      'NEURAL',
      'ROBOT',
    ],
    SubjectIcons.intelligence,
  ),
  (['VIDEOGIOCHI', 'GAME'], SubjectIcons.games),
  (['COMPUTER VISION', 'IMAGE', 'IMMAGIN'], SubjectIcons.vision),
  (['RETI', 'NETWORK', 'INTERNET', 'WEB'], SubjectIcons.networks),
  (['ALGORITM', 'ALGORITHM', 'HEURISTIC'], SubjectIcons.algorithms),
  (['PROGRAMM', 'SOFTWARE', 'CODING'], SubjectIcons.programming),
  (
    ['SISTEMI OPERATIVI', 'OPERATING SYSTEM', 'ARCHITETTURA DEGLI ELAB'],
    SubjectIcons.systems,
  ),
  (['INFORMATIC', 'COMPUTER', 'COMPUTING'], SubjectIcons.computing),
  (['STATISTIC', 'PROBABILIT'], SubjectIcons.statistics),
  // Before economics: "Diritto dell'economia" is law.
  (['DIRITTO', 'LAW', 'GIURIDIC', 'LEGAL', 'PENALE'], SubjectIcons.law),
  (['FARMAC', 'PHARMAC', 'TOSSICOLOG', 'TOXICOLOG'], SubjectIcons.drugs),
  (['VETERINAR', 'ZOOLOG', 'ANIMAL', 'ZOOTECN'], SubjectIcons.animals),
  (
    ['BOTANIC', 'AGRONOM', 'AGRARI', 'VEGETAL', 'PLANT', 'COLTIVAZION'],
    SubjectIcons.plants,
  ),
  (
    ['MEDICIN', 'CLINIC', 'PATOLOG', 'PATHOLOG', 'CHIRURG', 'ANATOM', 'INFERM'],
    SubjectIcons.medicine,
  ),
  (['CHIMIC', 'CHEMI', 'BIOCHIMIC', 'BIOCHEM'], SubjectIcons.chemistry),
  (['BIOLOG', 'GENETIC', 'GENOMIC', 'BIOTEC'], SubjectIcons.biology),
  (['GEOLOG', 'MINERALOG', 'PALEONTOLOG'], SubjectIcons.earth),
  (['GEOGRAF', 'GEOGRAPH'], SubjectIcons.geography),
  (
    ['FISICA', 'PHYSICS', 'ASTRONOM', 'MECCANICA', 'ELETTROMAGN'],
    SubjectIcons.physics,
  ),
  (
    ['MATEMATIC', 'MATHEMATIC', 'ALGEBR', 'GEOMETR', 'CALCOLO', 'CALCULUS'],
    SubjectIcons.maths,
  ),
  (
    ['ECONOM', 'FINANZ', 'FINANCE', 'MARKETING', 'AZIENDAL', 'MANAGEMENT'],
    SubjectIcons.economics,
  ),
  (['MUSIC'], SubjectIcons.music),
  (
    ['FILOSOF', 'PHILOSOPH', 'PSICOLOG', 'PSYCHOLOG', 'LOGIC'],
    SubjectIcons.thought,
  ),
  (['ARTE', 'ART', 'CINEMA', 'TEATRO', 'ESTETIC'], SubjectIcons.art),
  (
    ['LINGU', 'LANGUAGE', 'INGLESE', 'ENGLISH', 'LETTERATUR', 'LITERATURE'],
    SubjectIcons.languages,
  ),
  (['STORIA', 'HISTORY', 'ARCHEOLOG', 'ARCHAEOLOG'], SubjectIcons.history),
];

/// Short words that would match too much from their start alone.
const _whole = {'ART', 'ARTE', 'WEB', 'LAW', 'RETI', 'GAME'};

/// Scientific sectors, in the old ("INF/01") and new ("INFO-01/A") codes.
const _sectors = <(List<String>, AppDuotoneIcon)>[
  (['INF/', 'INFO-', 'ING-INF', 'IINF-'], SubjectIcons.computing),
  (['MAT/', 'MATH-'], SubjectIcons.maths),
  (['SECS-S', 'STAT-'], SubjectIcons.statistics),
  (['SECS-P', 'ECON-'], SubjectIcons.economics),
  (['FIS/', 'PHYS-'], SubjectIcons.physics),
  (['CHIM/', 'CHEM-'], SubjectIcons.chemistry),
  (['BIO/', 'BIOS-'], SubjectIcons.biology),
  (['MED/', 'MEDS-'], SubjectIcons.medicine),
  (['IUS/', 'GIUR-'], SubjectIcons.law),
  (['AGR/', 'AGRI-'], SubjectIcons.plants),
  (['VET/', 'MVET-'], SubjectIcons.animals),
  (['GEO/', 'GEOS-'], SubjectIcons.earth),
  (['M-GGR', 'GEOG-'], SubjectIcons.geography),
  (['L-ART', 'ARTE-'], SubjectIcons.art),
  (['L-LIN', 'L-FIL-LET', 'L-OR'], SubjectIcons.languages),
  (['M-STO', 'L-ANT', 'HIST-'], SubjectIcons.history),
  (['M-FIL', 'M-PSI', 'PHIL-', 'PSIC-'], SubjectIcons.thought),
];

/// The icon of a course: from the words of its [name], else from its
/// scientific [sector] when it is known, else a book.
AppDuotoneIcon courseIcon(String name, {String sector = ''}) {
  final text = ' ${normalizeName(name)} ';
  for (final (words, icon) in _words) {
    for (final word in words) {
      final end = _whole.contains(word) ? ' ' : '';
      if (text.contains(' $word$end')) return icon;
    }
  }
  final code = sector.trim().toUpperCase();
  for (final (prefixes, icon) in _sectors) {
    if (prefixes.any(code.startsWith)) return icon;
  }
  return SubjectIcons.generic;
}
