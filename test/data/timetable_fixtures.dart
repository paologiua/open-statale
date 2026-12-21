/// Trimmed and anonymized answers of the timetable portal
/// (orari.unimi.it/PortaleStudenti), with the shape seen on 2026-12-18.
library;

const yearsJs =
    'var anni_accademici_ec = {"2026":{"label":"2026\\/2027","valore":"2026"},'
    '"2025":{"label":"2025\\/2026","valore":"2025"},'
    '"2024":{"label":"2024\\/2025","valore":"2024"}};';

const coursesJs = '''
var elenco_attivita = [{"periodi": [{"label": "primo quadrimestre", "valore": "1-quadrimestre|segr_inf", "pub_type": "", "id": "944", "aa_id": "474", "facolta_code": "segr_inf"}], "pub_type": "cal", "label": "ALGORITMI E COMPLESSITA'  [A. Bianchi]", "valore": "ECFBA-89_1", "nome_insegnamento": "ALGORITMI E COMPLESSITA' ", "id": "494022", "docente": "A. Bianchi", "codice_combinato": "FBA^FBA-0^FBA-89", "default_grid": "0", "facolta_code": "segr_inf", "facolta_id": "6"},
{"periodi": [], "pub_type": "cal", "label": "Abilita' informatica  [C. Verdi]", "valore": "ECABB-29_1", "nome_insegnamento": "Abilita' informatica ", "id": "487430", "docente": "C. Verdi", "codice_combinato": "ABB^ABB-A^ABB-29", "default_grid": "0", "facolta_code": "segr_giuri", "facolta_id": "4"},
{"periodi": [], "pub_type": "cal", "label": "doppione", "valore": "ECABB-29_1", "nome_insegnamento": "Abilita' informatica ", "docente": "C. Verdi", "codice_combinato": "ABB^ABB-A^ABB-29"}];
''';

/// A lesson with every detail, as `grid_call.php` returns it.
const Map<String, Object?> lessonCell = {
  'CodiceGenerale': 'FBA-89',
  'CodiceCombinato': 'FBA^FBA-0^FBA-89',
  'informazioni_lezione': {
    'intestazione': 'Dettagli',
    'contenuto': {
      '1': [
        {
          'intestazione': 'Nome insegnamento',
          'contenuto': "<a href=\"index.php\">ALGORITMI E COMPLESSITA'</a>",
          'id': 'nome_corso',
        },
      ],
      '5': [
        {
          'intestazione': 'Aula',
          'contenuto':
              '<span style="font-weight:bold">Nome aula: </span>Bs<br><br/>'
              '<span style="font-weight:bold">Capacità: </span>58<br><br/>'
              '<span style="font-weight:bold">Sede: </span>Biologia '
              '[Via Celoria, 26, Milano, 20133]',
          'id': 'aula',
        },
      ],
    },
  },
  'codice_insegnamento': 'ECFBA-89_1',
  'nome_insegnamento': "ALGORITMI E COMPLESSITA'",
  'docente': 'Bianchi Anna',
  'mail_docente': ', anna.bianchi@unimi.it',
  'percorso_didattico':
      'INFORMATICA (Classe LM-18) [FBA] CDS MAGISTRALE - insegnamenti '
      'complementari - Unico',
  'data': '15-09-2026',
  'aula': 'Bs [Biologia]',
  'orario': '10:30 - 12:30',
  'tipo': 'Lezione',
  'ora_inizio': '10:30',
  'ora_fine': '12:30',
  'notes': 'Portare il <b>portatile</b>',
  'NoteSettimanali': 'Portare il portatile',
  'NoteAula': '',
  'Annullato': '0',
  'link_lezione_online': [
    {'link': 'https://unimi.zoom.us/j/123', 'label': 'Zoom'},
  ],
};

/// A cancelled lesson with no details box.
const Map<String, Object?> cancelledCell = {
  'CodiceGenerale': 'FBA-89',
  'codice_insegnamento': 'ECFBA-89_1',
  'nome_insegnamento': "ALGORITMI E COMPLESSITA'",
  'docente': 'Bianchi Anna, Verdi Carlo',
  'mail_docente': ', anna.bianchi@unimi.it, carlo.verdi@unimi.it',
  'data': '08-09-2026',
  'aula': 'Aula 201 [Settore didattico]',
  'tipo': 'Esercitazione',
  'ora_inizio': '14:30',
  'ora_fine': '16:00',
  'Annullato': '1',
  'link_lezione_online': <Object?>[],
};
