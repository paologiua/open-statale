import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/scraping/unimi_html_parser.dart';

// Synthetic pages with the same structure as unimia/CAS. All data invented.
const homeHtml = '''
<html><body>
<div id="welcome"><h2>Home: MARIO ROSSI</h2></div>
<div id="div_profilo"><div><div><ul>
  <li>Tipo di corso: Laurea Magistrale</li>
  <li>Corso: INFORMATICA</li>
  <li>Anno: 2</li>
  <li>Matricola: 123456</li>
  <li>Residenza: VIA ESEMPIO 1 MILANO</li>
  <li>Email: mario.rossi@studenti.unimi.it</li>
</ul></div></div></div>
<div id="pt-portlet-content-225"><div class="portlet_container"><div>
<strong>Esami registrati (in piano):</strong> 5<br>
<strong>Media dei voti (esami in piano):</strong> 28.5<br>
<strong>Ultimo esame in piano registrato:</strong> ALGORITMI AVANZATI, 15-02-2026, 30<br>
<strong>CFU totali (esami e altre attività in piano e fuori piano):</strong> 42<br>
</div></div></div>
<div id="div_pds_carriera_chiuso_99999X"></div>
<div id="div_pds_carriera_aperto_99999X" style="display:none">
  <table id="tabella_pds_carriera_99999X">
    <thead><tr><th>Codice</th><th>Insegnamento</th><th>CFU</th></tr></thead>
    <tbody>
      <tr><td>X0001-</td><td>ALGORITMI AVANZATI</td><td>6</td></tr>
      <tr><td>X0002-</td><td>PROVA FINALE</td><td>39</td></tr>
    </tbody>
  </table>
</div>
<div id="div_carta" class="portlet_container bg1"><span></span><span>Il tuo badge Carta La Statale è attivo per i servizi universitari. <br></span><span>Hai smarrito il tuo badge?</span></div>
<div class="customappText" id="pt-portlet-content-362"><div class="portlet_container bg1"><tbody><tr>
  <td><strong>Matricola: </strong><span>123456</span></td> <br>
  <td><strong>Stato: </strong><span>Non risultano iscrizioni a tempo parziale.</span></td>
  <td><span style="display: none">FT</span></td>
</tr></tbody></div></div>
<div class="customappText" id="pt-portlet-content-310"><div class="portlet_container bg2"><div class="easyClearing">
  <div class="floatLeft"><p><strong>Hai effettuato </strong> 2 iscrizione/i:</p>
    <ul><li>ALGORITMI AVANZATI</li><li>BASI DI DATI</li></ul></div>
  <div class="floatRight"><p><h4>Appelli</h4></p></div>
</div></div>
<div class="div_dettagli_basic"><span class="extended"><a href="javascript:void(pt_310.request('https://unimia.unimi.it/portal/server.pt/gateway/PTARGS_0_0_310_207_0_43/http%3B/portlets.alui.unimi.it%3B8880/portale_utenti_cocoon_portlet/esami2.html?extended-view=true&amp;questionari=true'));">Vedi iscrizioni</a></span></div></div>
<div id="div_link_iscrizioni_contenitori"><p>Prossimi laboratori e seminari:</p><div id="div_prossimicontenitori"><ul>
  <li>Laboratorio di Robotica - Data: 07/01/2027 - Aula 3 ISCRIZIONE dal 12/10/2026 al 09/11/2026</li>
  <li>Laboratorio di Robotica - Data: 07/01/2027 - Aula 3 ISCRIZIONE dal 12/10/2026 al 09/11/2026</li>
  <li>Seminario sulla sicurezza - Data: 18/12/2026 ISCRIZIONE dal 15/10/2026 al 01/12/2026</li>
</ul></div></div>
<div id="div_verbali_web" class="portlet_container bg2"><div class="bordedtop"><p><h4>Se devi accettare o rifiutare un voto puoi farlo entro 10 giorni.</h4></p></div><div>Non hai esiti d'esame in attesa di accettazione</div></div>
<div class="portlet_container bg3" id="div_situazione_amministrativa"><div id="lista-tasse"><h4>Anno accademico: 2026 - 2027</h4><table><thead><tr><th>Causale tasse</th><th>Rata</th><th>Importo dovuto</th><th>Importo pagato</th><th>Data pagamento</th><th>Importo da pagare</th></tr></thead><tbody>
  <tr><td>CONTRIB. REGIONE LOMBARDIA </td><td>1 </td><td>140 euro</td><td>140 euro</td><td>01-10-2026 </td><td>0 euro</td></tr>
  <tr><td>CONTR.2 RATA </td><td>2 </td><td>1.250,50 euro</td><td>0 euro</td><td>-- </td><td>1.250,50 euro</td></tr>
</tbody></table></div>
<div id="lista-messaggi"><ul><li>E' possibile pagare la seconda rata un mese prima della scadenza 02/02/2027. </li></ul></div></div>
<div class="customappText" id="pt-portlet-content-352"><div class="portlet_container_outer"><div class="portlet_container bg1">
  <div><label>Chiusura biblioteche</label><i></i><div class="content"><span><p>Le biblioteche resteranno chiuse il 24 dicembre.</p></span></div></div>
  <div><label>Graduatoria borse</label><i></i><div class="content"><span><p>Sono state pubblicate le graduatorie.</p></span><a href="https://www.unimi.it/avviso">Vedi dettagli</a></div></div>
  <a href="https://www.unimi.it/it/node/7704/">Tutti gli avvisi</a>
</div></div></div>
</body></html>
''';

const bookingsHtml = '''
<div class="portlet_container_outer"><div class="dettagli_expanded" id="appelli_advanced"><table summary="Iscrizioni agli esami">
<caption class="prefCaption">Iscrizioni agli appelli non trascorsi:</caption>
<tr><th>INSEGNAMENTO</th><th>DATA</th><th>LUOGO</th><th>DOCENTE</th><th>POSIZ.</th><th>AVVISI</th><th>RIEPILOGO</th></tr>
<tr><td>ALGORITMI AVANZATI</td><td>20/01/2027<br/>ore 09:30</td><td>Aula 201</td><td>Anna Bianchi</td><td>4</td><td/><td><a href="#">PDF</a></td></tr>
<tr><td>BASI DI DATI</td><td>03/02/2027<br/>ore 14:00</td><td/><td>Luca Verdi</td><td>12</td><td/><td><a href="#">PDF</a></td></tr>
</table></div></div>
''';

const pendingResultsHtml = '''
<html><body><div id="div_verbali_web" class="portlet_container bg2"><table>
<tr><th>Insegnamento</th><th>Voto</th></tr>
<tr><td>ALGORITMI AVANZATI</td><td>28</td></tr>
</table></div></body></html>
''';

// Same structure as a notice page on www.unimi.it (Drupal).
const noticeHtml = '''
<html><body>
<h1 class="page-header"><span>Graduatoria borse di studio</span></h1>
<div class="main-container container"><div class="region region-content">
<div class="row bs-2col-bricked node node--type-avviso node--view-mode-full">
  <div class="col-sm-12 bs-region bs-region--top"><div class="grey bottom20"><time>Venerdì, 4 Dicembre, 2026</time></div></div>
  <div class="col-sm-7 bs-region bs-region--top-left"><div class="field field--name-body field--type-text-with-summary field--label-hidden field--item">
    <p>Sono state pubblicate le graduatorie definitive.</p>
    <p>L'esito è disponibile in <a href="https://studente.unimi.it/dirittoallostudio/">Sportello online</a>.</p>
    <ul><li>Primo anno</li><li>Anni successivi</li></ul>
    <p> </p>
  </div>
  <div class="field field--name-field-documento"><div class="field--item"><span class="file-link"><a href="/sites/default/files/graduatoria.pdf" type="application/pdf">Graduatoria completa</a></span></div></div>
  </div>
  <div class="col-sm-5 bs-region bs-region--top-right"><div class="elenco-allegati"><div class="icon-link bottom10"><a href="https://borse.example.org/">Visita il sito delle borse</a></div></div></div>
</div></div></div>
<div class="field field--name-body"><p>Testo del footer</p></div>
</body></html>
''';

// Same structure as www.unimi.it/it/archivio-avvisi filtered by profile: a
// "profili" view, then the "avvisi" view with the results.
const noticeListHtml = '''
<html><body>
<div class="view view-profili view-id-profili"><div class="view-content">
  <div class="col-sm-4 views-row views-row"><div class="blu-title">Non un avviso</div></div>
</div></div>
<div class="view view-avvisi view-id-avvisi view-display-id-block_3"><div class="view-content">
  <div class="col-sm-4 views-row views-row"><div class="layout ds-1col clearfix"><div class="paragraph card-content"><div class="card-content">
    <div class="blu-title nero pad0"> Chiusura uffici </div>
    <div class="bp-text"><p>Gli uffici resteranno chiusi il 24 dicembre.</p></div>
  </div></div></div></div>
  <div class="col-sm-4 views-row views-row"><div class="layout ds-1col clearfix"><div class="paragraph card-content"><div class="card-content">
    <div class="blu-title pad0 icon arrow"><a href="/it/archivio-avvisi/graduatoria-borse" hreflang="it"> Graduatoria borse </a></div>
    <div class="data-grey bottom20"> <time datetime="2026-12-04T12:00:00Z">Ven, 04/12/2026</time> </div>
    <div class="bp-text"><p>Sono state pubblicate le graduatorie.</p></div>
  </div></div></div></div>
  <div class="col-sm-4 views-row views-row"><div class="layout ds-1col clearfix"><div class="paragraph card-content"><div class="card-content">
    <div class="blu-title nero pad0"> Proroga immatricolazioni </div>
    <div class="data-grey bottom20"> <time datetime="2026-09-14T23:30:00Z">Mar, 15/09/2026</time> </div>
    <div class="bp-text"><p><span>Le immatricolazioni sono prorogate. Vedi le <a href="mailto:segreteria@example.org">segreterie</a>.</span></p></div>
    <div class="top10"><div class="icon link"><a href="/it/corsi/elenco">Scopri di più</a></div></div>
    <div class="field field--name-field-documento"><div class="field--item"><span class="file-link"><a href="https://www.unimi.it/sites/default/files/2026-10/Avviso%20proroga.pdf" type="application/pdf; length=137973">Avviso proroga</a></span></div></div>
  </div></div></div></div>
  <div class="col-sm-4 views-row views-row"><div class="blu-title nero pad0"> Chiusura uffici </div></div>
</div></div>
</body></html>
''';

const careerHtml = '''
<html><body>
<div class="portlet_container bg2"><div id="div_esami_studente">
<div><label>Corso di studio - </label> INFORMATICA</div>
<table summary="Esami sostenuti in piano">
<caption class="prefCaption"><strong>Esami registrati (in piano):</strong> 3</caption>
<thead><tr><th scope="col">INSEGNAMENTO</th><th scope="col">SETTORE</th><th scope="col">VOTO</th><th scope="col">DATA DELL'ESAME</th><th scope="col">CFU</th></tr></thead>
<tfoot><tr><td>Media ponderata degli esami con i punti aggiuntivi assegnati dal Regolamento del corsi di studi</td><td/><td>28.66667</td><td/><td>18.00</td></tr></tfoot>
<tbody>
<tr><td>ALGORITMI AVANZATI</td><td>INF/01              </td><td>30L</td><td>15-02-2026</td><td>6</td></tr>
<tr><td>BASI DI DATI</td><td>INF/01              </td><td>27</td><td>20-01-2026</td><td>9</td></tr>
<tr><td>ENGLISH PROFICIENCY</td><td>L-LIN/12</td><td>APPR</td><td>10-12-2025</td><td>3</td></tr>
</tbody></table>
<div id="info_cfu"><table><thead><tr><th>TIPOLOGIA</th><th>TOTALE CFU</th></tr></thead>
<tfoot><tr><td>TOTALE</td><td>18.00</td></tr></tfoot>
<tbody><tr><td>Crediti in piano</td><td>18.00</td></tr></tbody></table></div>
</div></div>
</body></html>
''';

const loginErrorHtml = '''
<html><body><form>
<input type="hidden" name="execution" value="abc123" />
<input type="hidden" name="_eventId" value="submit" />
<input type="text" name="username" value="" />
</form>
<div class="container-error alert"><div class="usr-pwd-not-valid">
  <h4>Credenziali non valide</h4>
  <span>Controlla email e password</span><span></span>
</div></div>
</body></html>
''';

void main() {
  test('parses the profile', () {
    final profile = UnimiHtmlParser.parseProfile(BeautifulSoup(homeHtml));
    expect(profile.name, 'Mario Rossi');
    expect(profile.degreeType, 'Laurea Magistrale');
    expect(profile.degree, 'INFORMATICA');
    expect(profile.year, 2);
    expect(profile.serialNumber, '123456');
    expect(profile.residence, 'Via Esempio 1 Milano');
    expect(profile.email, 'mario.rossi@studenti.unimi.it');
  });

  test('parses the curriculum from a container with a career suffix', () {
    final rows = UnimiHtmlParser.parseCurriculum(BeautifulSoup(homeHtml));
    expect(rows.map((r) => [r.code, r.course, r.cfu]), [
      ['X0001', 'ALGORITMI AVANZATI', '6'],
      ['X0002', 'PROVA FINALE', '39'],
    ]);
  });

  test('parses the career summary', () {
    final career = UnimiHtmlParser.parseCareer(BeautifulSoup(homeHtml));
    expect(career.recordedExamsNumber, 5);
    expect(career.votesAverage, 28.5);
    expect(career.totalCfu, 42);
    expect(career.lastRecordedExam.course, 'ALGORITMI AVANZATI');
    expect(career.lastRecordedExam.date, '15-02-2026');
    expect(career.lastRecordedExam.vote, '30');
  });

  test('parses the transcript from the career tab', () {
    final transcript = UnimiHtmlParser.parseTranscript(careerHtml);
    expect(
      transcript.exams.map((e) => [e.course, e.sector, e.vote, e.date, e.cfu]),
      [
        ['ALGORITMI AVANZATI', 'INF/01', '30L', '15-02-2026', 6.0],
        ['BASI DI DATI', 'INF/01', '27', '20-01-2026', 9.0],
        ['ENGLISH PROFICIENCY', 'L-LIN/12', 'APPR', '10-12-2025', 3.0],
      ],
    );
    expect(transcript.weightedAverage, closeTo(28.66667, 1e-9));
    expect(transcript.totalCfu, 18);
    expect(transcript.graduationBase, closeTo(105.11, 0.01));
  });

  test('reads grades, honours and pass marks', () {
    final exams = UnimiHtmlParser.parseTranscript(careerHtml).exams;
    expect(exams.map((e) => e.grade), [30, 27, null]);
    expect(exams.map((e) => e.cumLaude), [true, false, false]);
  });

  test('returns an empty transcript for an unrelated page', () {
    final transcript = UnimiHtmlParser.parseTranscript('<html></html>');
    expect(transcript.exams, isEmpty);
    expect(transcript.weightedAverage, 0);
  });

  test('includes the transcript in the student data', () {
    final data = UnimiHtmlParser.parseStudentData(
      homeHtml,
      careerHtml: careerHtml,
    );
    expect(data.transcript.exams, hasLength(3));
  });

  test('finds the detailed bookings URL in the home page', () {
    expect(
      UnimiHtmlParser.bookingsUrl(homeHtml),
      'https://unimia.unimi.it/portal/server.pt/gateway/PTARGS_0_0_310_207_0_43/'
      'http%3B/portlets.alui.unimi.it%3B8880/portale_utenti_cocoon_portlet/'
      'esami2.html?extended-view=true&questionari=true',
    );
    expect(UnimiHtmlParser.bookingsUrl('<html></html>'), isNull);
  });

  test('parses the detailed exam bookings', () {
    final bookings = UnimiHtmlParser.parseBookingsTable(bookingsHtml);
    expect(
      bookings.map(
        (b) => [b.course, b.date, b.time, b.place, b.teacher, b.position],
      ),
      [
        [
          'ALGORITMI AVANZATI',
          '20/01/2027',
          '09:30',
          'Aula 201',
          'Anna Bianchi',
          '4',
        ],
        ['BASI DI DATI', '03/02/2027', '14:00', '', 'Luca Verdi', '12'],
      ],
    );
    expect(bookings.first.day, DateTime(2027, 1, 20));
  });

  test('falls back to the booked course names of the home page', () {
    final data = UnimiHtmlParser.parseStudentData(homeHtml);
    expect(data.bookings.map((b) => b.course), [
      'ALGORITMI AVANZATI',
      'BASI DI DATI',
    ]);
    expect(data.bookings.first.date, isEmpty);

    final detailed = UnimiHtmlParser.parseStudentData(
      homeHtml,
      bookingsHtml: bookingsHtml,
    );
    expect(detailed.bookings.first.time, '09:30');
  });

  test('parses badge, part-time and pending results', () {
    final status = UnimiHtmlParser.parseStatus(BeautifulSoup(homeHtml));
    expect(status.badgeActive, isTrue);
    expect(status.fullTime, isTrue);
    expect(status.partTime, 'Non risultano iscrizioni a tempo parziale.');
    expect(status.pendingResults, isEmpty);

    final pending = UnimiHtmlParser.parseStatus(
      BeautifulSoup(pendingResultsHtml),
    );
    expect(pending.pendingResults, ['ALGORITMI AVANZATI · 28']);
  });

  test('tells the parts the portal leaves out from those with nothing', () {
    expect(UnimiHtmlParser.parseStudentData(homeHtml).problem, isNull);
    // As it answered on 29/12/2026: the boxes with only their fixed text.
    final data = UnimiHtmlParser.parseStudentData('''
<html><body><div id="welcome"><h2>Home: MARIO ROSSI</h2></div>
<div id="div_profilo"><div class="easyClearing"> </div></div>
<div id="div_verbali_web" class="portlet_container bg2"><div><a href="#">Vedi gli esiti dei tuoi esami</a></div>
<div class="bordedtop"><p>Se devi accettare o rifiutare un voto puoi farlo entro 10 giorni.</p></div></div>
</body></html>''');
    expect(data.profile.name, 'Mario Rossi');
    expect(data.profile.available, isFalse);
    expect(data.fees.available, isFalse);
    expect(data.status.pendingResults, isEmpty);
    expect(
      (data.problem! as StateError).message,
      'Home page without personal data, fees, results to accept',
    );
    // An empty list is an answer.
    final none = UnimiHtmlParser.parseFees(
      BeautifulSoup('<html><body><div id="lista-tasse"></div></body></html>'),
    );
    expect(none.available, isTrue);
    expect(none.items, isEmpty);
  });

  test('parses the tuition fees', () {
    final fees = UnimiHtmlParser.parseFees(BeautifulSoup(homeHtml));
    expect(fees.academicYear, '2026 - 2027');
    expect(
      fees.items.map(
        (f) => [f.reason, f.installment, f.due, f.paid, f.paymentDate, f.toPay],
      ),
      [
        ['CONTRIB. REGIONE LOMBARDIA', '1', 140.0, 140.0, '01-10-2026', 0.0],
        ['CONTR.2 RATA', '2', 1250.5, 0.0, '', 1250.5],
      ],
    );
    expect(fees.toPay, 1250.5);
    expect(fees.nextDeadline, '02/02/2027');
  });

  group('events', () {
    // The registration service's list, as the server sends it. Invented data.
    const html = '''
<table class="table table-bordered table-striped smart-table" cellspacing="0">
<thead><tr><th>Nome</th><th>Data inizio iscrizione</th><th>Data fine iscrizione</th><th>Data</th><th></th></tr></thead>
<tbody>
<tr><td><span>Laboratorio di Robotica</span></td><td><span>12/10/2026</span></td><td><span>09/11/2026</span></td><td><span>07/01/2027 14:30</span></td>
<td><a class="btn btn-primary" href="./EventiDisponibiliPage?3-1.ILinkListener-x"><em>
  Iscrizione</em></a></td></tr>
<tr><td><span>SLAM test for IMS students (B1 level)</span></td><td><span>21/12/2026</span></td><td><span>12/01/2027</span></td><td><span>19/01/2027 09:30</span></td>
<td><span class="btn btn-primary" disabled="disabled"><em>
  Iscrizione</em></span></td></tr>
</tbody></table>''';

    test('reads the list and which events are open to the student', () {
      final events = UnimiHtmlParser.parseEvents(html);
      expect(
        events.map(
          (e) => [
            e.title,
            e.date,
            e.registrationFrom,
            e.registrationTo,
            e.available,
          ],
        ),
        [
          [
            'Laboratorio di Robotica',
            '07/01/2027 14:30',
            '12/10/2026',
            '09/11/2026',
            true,
          ],
          [
            'SLAM test for IMS students (B1 level)',
            '19/01/2027 09:30',
            '21/12/2026',
            '12/01/2027',
            false,
          ],
        ],
      );
    });

    test('has no events without a table', () {
      expect(UnimiHtmlParser.parseEvents('<html></html>'), isEmpty);
    });

    test('refuses a table it does not know', () {
      expect(
        () => UnimiHtmlParser.parseEvents(
          '<table><tr><th>Titolo</th></tr><tr><td>x</td></tr></table>',
        ),
        throwsFormatException,
      );
    });
  });

  test('parses the notices', () {
    final notices = UnimiHtmlParser.parseNotices(BeautifulSoup(homeHtml));
    expect(notices.map((n) => [n.title, n.body, n.url]), [
      [
        'Chiusura biblioteche',
        'Le biblioteche resteranno chiuse il 24 dicembre.',
        '',
      ],
      [
        'Graduatoria borse',
        'Sono state pubblicate le graduatorie.',
        'https://www.unimi.it/avviso',
      ],
    ]);
  });

  test('parses a notice page', () {
    final detail = UnimiHtmlParser.parseNoticeDetail(noticeHtml);
    expect(detail.title, 'Graduatoria borse di studio');
    expect(detail.date, 'Venerdì, 4 Dicembre, 2026');
    expect(detail.paragraphs, [
      'Sono state pubblicate le graduatorie definitive.',
      "L'esito è disponibile in Sportello online.",
      'Primo anno',
      'Anni successivi',
    ]);
  });

  test('reads the links and documents of a notice page', () {
    final links = UnimiHtmlParser.parseNoticeDetail(noticeHtml).links;
    expect(links.map((l) => [l.label, l.url, l.isPdf]), [
      [
        'Sportello online',
        'https://studente.unimi.it/dirittoallostudio/',
        false,
      ],
      [
        'Graduatoria completa',
        'https://www.unimi.it/sites/default/files/graduatoria.pdf',
        true,
      ],
      ['Visita il sito delle borse', 'https://borse.example.org/', false],
    ]);
  });

  test('parses the notice list of the site', () {
    final notices = UnimiHtmlParser.parseNoticeList(noticeListHtml);
    expect(notices.map((n) => [n.title, n.date, n.url, n.body]), [
      [
        'Chiusura uffici',
        '',
        '',
        'Gli uffici resteranno chiusi il 24 dicembre.',
      ],
      [
        'Graduatoria borse',
        '04/12/2026',
        'https://www.unimi.it/it/archivio-avvisi/graduatoria-borse',
        'Sono state pubblicate le graduatorie.',
      ],
      [
        'Proroga immatricolazioni',
        '15/09/2026',
        '',
        'Le immatricolazioni sono prorogate. Vedi le segreterie.',
      ],
    ]);
    expect(notices[0].hasDetail, isFalse);
    expect(notices[2].links.map((l) => [l.label, l.url, l.isPdf]), [
      ['segreterie', 'mailto:segreteria@example.org', false],
      ['Scopri di più', 'https://www.unimi.it/it/corsi/elenco', false],
      [
        'Avviso proroga',
        'https://www.unimi.it/sites/default/files/2026-10/Avviso%20proroga.pdf',
        true,
      ],
    ]);
  });

  test('prefers the site notices to the portal box', () {
    final fromSite = UnimiHtmlParser.parseStudentData(
      homeHtml,
      noticesHtml: noticeListHtml,
    );
    expect(fromSite.notices, hasLength(3));

    final fromPortal = UnimiHtmlParser.parseStudentData(
      homeHtml,
      noticesHtml: '<html></html>',
    );
    expect(fromPortal.notices.map((n) => n.title), [
      'Chiusura biblioteche',
      'Graduatoria borse',
    ]);
  });

  test('returns an empty notice for an unrelated page', () {
    final detail = UnimiHtmlParser.parseNoticeDetail('<html></html>');
    expect(detail.title, isEmpty);
    expect(detail.paragraphs, isEmpty);
  });

  test('returns empty data for an unrelated page', () {
    final data = UnimiHtmlParser.parseStudentData('<html></html>');
    expect(data.profile.name, '');
    expect(data.curriculum, isEmpty);
    expect(data.career.recordedExamsNumber, 0);
    expect(data.bookings, isEmpty);
    expect(data.status.pendingResults, isEmpty);
    expect(data.fees.items, isEmpty);
    expect(data.notices, isEmpty);
  });

  test('reads only the hidden fields of the login form', () {
    expect(UnimiHtmlParser.parseLoginFormFields(loginErrorHtml), {
      'execution': 'abc123',
      '_eventId': 'submit',
    });
  });

  test('reads the CAS login error', () {
    final error = UnimiHtmlParser.parseLoginError(loginErrorHtml);
    expect(error?.title, 'Credenziali non valide');
    expect(error?.message, 'Controlla email e password');
  });

  test('without a word on the credentials there is no login error', () {
    expect(UnimiHtmlParser.parseLoginError('<html></html>'), isNull);
  });
}
