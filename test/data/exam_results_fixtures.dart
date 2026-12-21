// Pages of the exam results service as the server sends them (a browser shows
// them changed by scripts), with invented data.

const resultsHomeHtml = '''
<html><body>
<a href="./checkLogin.asp?1-1.ILinkListener-navigationButton-esitiFinaliLink">Vedi esiti</a>
<a href="./ClosingPage">Logout</a>
<form method="post" action="./checkLogin.asp?1-1.IFormSubmitListener-form">
<a href="./checkLogin.asp?1-1.ILinkListener-form-esitiFinali-link"><h2>Esiti finali</h2></a>
<a href="./checkLogin.asp?1-1.ILinkListener-form-esitiParziali-link"><h2>Esiti parziali</h2></a>
<a href="./checkLogin.asp?1-1.ILinkListener-form-esitiProve-link"><h2>Esiti prove in itinere</h2></a>
</form></body></html>
''';

// The link in "Azioni" is made up: its real form is not known.
const examResultsHtml = '''
<html><body><form><h2>Esiti finali</h2>
<table class="table table-bordered table-striped smart-table"><thead><tr>
<th><a href="./esitiFinali?2-1.ILinkListener-form-verbaliContainer-insegnamentoOrder-orderByLink">Insegnamento e codice</a></th><th>CFU</th><th>Data di sostenimento</th><th>Esito</th><th>Presidente</th><th>Stato</th><th>Data pubblicazione</th><th>Azioni</th></tr></thead>
<tbody>
<tr> <td><span>ALGORITMI AVANZATI</span> (<span>F1X01-</span>)</td> <td><span>6</span></td> <td><span>10/02/2026</span></td> <td><span>28</span></td> <td><span>NERI</span>
 <span>GIULIA</span></td> <td><span>Accettato il 13/02/2026 18:30</span> - </td> <td><span>12/02/2026</span></td> <td> <a href="./esitiFinali?2-1.ILinkListener-form-azioni-1">x</a> </td> </tr>
<tr> <td><span>RETI (AVANZATE)</span> (<span>F1X02-</span>)</td> <td><span>6</span></td> <td><span>20/01/2026</span></td> <td><span>Ritirato</span></td> <td><span>BIANCHI</span> <span>ANNA</span></td> <td><span>Esito in sola consultazione</span> - </td> <td><span>21/01/2026</span></td> <td> </td> </tr>
</tbody></table></form></body></html>
''';

const intermediateResultsHtml = '''
<html><body><form><h2>Esiti prove in itinere</h2>
<table><thead><tr><th>Insegnamento e codice</th><th>Appello</th><th>CFU</th><th>Data di sostenimento</th><th>Esito</th><th>Presidente</th><th>Data pubblicazione</th></tr></thead><tbody><tr> <td><span>CRITTOGRAFIA</span> (<span>F1X03-</span>)</td> <td><span>Prova in itinere CRITTOGRAFIA</span></td> <td><span>6</span></td> <td><span>05/05/2026</span></td> <td><span>29</span></td> <td><span>NERI</span> <span>GIULIA</span></td> <td><span>08/05/2026</span></td> </tr></tbody></table>
</form></body></html>
''';

const noResultsHtml = '''
<html><body><form><h2>Esiti finali</h2><div><h3>Nessun esito.</h3></div></form></body></html>
''';
